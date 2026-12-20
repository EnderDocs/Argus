import { useEffect, useState, type FormEvent } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { useQueryClient } from '@tanstack/react-query';
import { Check, FileText, Plus, Trash2 } from 'lucide-react';
import { DatasetDraft, post, put } from './api';
import { Checkbox, Empty, Panel, Pill, RequireUser, Toggle, useData, useUser } from './common';

type UploadResult = {
  token: string | null;
  filename?: string;
  size?: number;
  valid: boolean;
  errors: { line: number; column: string | null; message: string }[];
  warnings: string[];
  columns?: string[];
  total_rows?: number;
  preview_json: unknown;
  quality: number;
  metrics: Record<string, unknown>;
};

const STEPS = ['Informação', 'Sensores', 'Ficheiro', 'Publicação'];

function nextDatasetVersion(version: string): string {
  const match = version.match(/^(.*?)(\d+)$/);
  if (!match) return version;
  return `${match[1]}${Number(match[2]) + 1}`;
}

export function UploadWizard() {
  const user = useUser();
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const { id, draftId } = useParams();
  const routeDatasetId = id ? Number(id) : undefined;
  const editPath = routeDatasetId ? `/datasets/${routeDatasetId}/edit` : '';
  const draftPath = draftId ? `/datasets/drafts/${draftId}` : '';
  const { data: existingDataset, isLoading: loadingDataset, error: datasetError } = useData<{
    dataset_id: number;
    name: string;
    dataset_version: string;
    description: string;
    visibility: string;
    price: string;
    sample_rate: string;
    device_model: string;
    connection: string;
    tags: string[];
    sensors: { model: string; position: string; details: string | null }[];
  }>(editPath, !!editPath);
  const { data: existingDraft, isLoading: loadingDraft, error: draftError } = useData<DatasetDraft>(draftPath, !!draftPath);
  const targetDatasetId = routeDatasetId ?? existingDraft?.dataset_id ?? undefined;
  const isNewVersion = !!targetDatasetId;
  const [step, setStep] = useState(1);
  const [hydrated, setHydrated] = useState(!routeDatasetId && !draftId);
  const [draftKey, setDraftKey] = useState(draftId ?? '');
  const [saveMessage, setSaveMessage] = useState('');
  const [metadata, setMetadata] = useState({
    name: '', dataset_version: 'v1.0', description: '', visibility: 'publico',
    price: '0', sample_rate: '', device_model: '', connection: 'wired', tags: '',
  });
  const [sensors, setSensors] = useState([{ model: '', position: '', details: '' }]);
  const [upload, setUpload] = useState<UploadResult | null>(null);
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);
  const [realData, setRealData] = useState(false);
  const [acceptRequests, setAcceptRequests] = useState(false);

  useEffect(() => {
    if (hydrated) return;
    if (existingDraft && draftId) {
      const draftDataset = existingDraft.dataset;
      if (draftDataset) {
        setMetadata(current => ({
          ...current,
          name: draftDataset.name,
          dataset_version: draftDataset.dataset_version,
          description: draftDataset.description,
          visibility: draftDataset.visibility,
          price: draftDataset.price,
          sample_rate: draftDataset.sample_rate,
          device_model: draftDataset.device_model,
          connection: draftDataset.connection,
          tags: draftDataset.tags.join(', '),
          ...existingDraft.metadata,
        }));
      } else {
        setMetadata(current => ({ ...current, ...existingDraft.metadata }));
      }
      if (existingDraft.sensors.length) setSensors(existingDraft.sensors);
      else if (draftDataset?.sensors.length) setSensors(draftDataset.sensors.map(sensor => ({ ...sensor, details: sensor.details ?? '' })));
      if (existingDraft.upload) setUpload(existingDraft.upload);
      setStep(existingDraft.step);
      setRealData(existingDraft.real_data);
      setAcceptRequests(existingDraft.accept_requests);
      setDraftKey(existingDraft.draft_id);
      setHydrated(true);
      return;
    }
    if (existingDataset && isNewVersion) {
      setMetadata({
        name: existingDataset.name,
        dataset_version: nextDatasetVersion(existingDataset.dataset_version),
        description: existingDataset.description,
        visibility: existingDataset.visibility,
        price: existingDataset.price,
        sample_rate: existingDataset.sample_rate,
        device_model: existingDataset.device_model,
        connection: existingDataset.connection,
        tags: existingDataset.tags.join(', '),
      });
      setSensors(existingDataset.sensors.map(sensor => ({ ...sensor, details: sensor.details ?? '' })));
      setHydrated(true);
    }
  }, [draftId, existingDataset, existingDraft, hydrated, isNewVersion]);

  const tagList = metadata.tags.split(',').map(tag => tag.trim()).filter(Boolean);
  const hasSensor = sensors.some(sensor => sensor.model.trim() && sensor.position.trim());
  const readyToPublish = metadata.name.trim().length > 0
    && metadata.description.trim().length >= 100
    && hasSensor
    && tagList.length > 0
    && !!upload?.valid;

  function updateMetadata(field: string, value: string) {
    setMetadata(current => ({ ...current, [field]: value }));
  }
  function updateSensor(index: number, field: string, value: string) {
    setSensors(current => current.map((sensor, i) => i === index ? { ...sensor, [field]: value } : sensor));
  }
  function addTag(value: string) {
    const clean = value.trim();
    if (!clean) return;
    if (!tagList.includes(clean)) updateMetadata('tags', [...tagList, clean].join(', '));
  }

  async function validateCsv(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setBusy(true);
    setError('');
    try {
      const result = await post<UploadResult>('/datasets/upload', new FormData(e.currentTarget));
      setUpload(result);
      setSaveMessage('');
      if (!result.valid) setError(result.errors.map(item => `Linha ${item.line}${item.column ? ` · ${item.column}` : ''}: ${item.message}`).join('\n'));
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : 'Falha no upload.');
    } finally {
      setBusy(false);
    }
  }

  async function publish() {
    if (!upload?.token || !upload.valid) return;
    setBusy(true);
    setError('');
    try {
      const payload = {
        ...(draftKey ? { draft_id: draftKey } : {}),
        ...metadata,
        price: metadata.visibility === 'publico' ? 0 : Number(metadata.price),
        sample_rate: metadata.sample_rate ? Number(metadata.sample_rate) : null,
        tags: tagList,
        sensors: sensors.filter(sensor => sensor.model.trim() && sensor.position.trim()),
        upload_token: upload.token,
      };
      const result = await post<{ dataset_id: number }>(targetDatasetId ? `/datasets/${targetDatasetId}/version` : '/datasets', payload);
      navigate(`/datasets/${result.dataset_id}`);
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : 'Falha na publicação.');
    } finally {
      setBusy(false);
    }
  }

  async function saveDraft() {
    setBusy(true);
    setError('');
    setSaveMessage('');
    try {
      const payload = {
        ...(draftKey ? { draft_id: draftKey } : {}),
        ...(isNewVersion ? { dataset_id: targetDatasetId } : {}),
        step,
        metadata,
        sensors,
        upload_token: upload?.token ?? null,
        real_data: realData,
        accept_requests: acceptRequests,
      };
      const draft = draftKey
        ? await put<DatasetDraft>(`/datasets/drafts/${draftKey}`, payload)
        : await post<DatasetDraft>('/datasets/drafts', payload);
      setDraftKey(draft.draft_id);
      await queryClient.invalidateQueries({ queryKey: ['/datasets/drafts'] });
      setSaveMessage('Rascunho guardado. Podes continuar mais tarde em Os meus rascunhos.');
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : 'Falha ao guardar o rascunho.');
    } finally {
      setBusy(false);
    }
  }

  if (!user?.roles.includes('contribuidor')) {
    return <RequireUser><div className="page-inner"><div className="page-title"><h1>Submeter dataset</h1></div><Empty>Esta ação requer o papel Contribuidor.</Empty></div></RequireUser>;
  }

  if ((loadingDataset && routeDatasetId) || (loadingDraft && draftId) || !hydrated) {
    return <div className="page-inner"><p className="loading" role="status">A carregar…</p></div>;
  }
  if ((datasetError && routeDatasetId) || (draftError && draftId)) {
    const loadingError = (datasetError ?? draftError) as Error;
    return <div className="page-inner"><div className="notice error" role="alert">{loadingError.message}</div></div>;
  }

  const checklist = [
    { label: 'Metadados completos', ok: metadata.name.trim().length > 0 && metadata.description.trim().length >= 100 },
    { label: 'Pelo menos 1 sensor', ok: hasSensor },
    { label: 'Ficheiro CSV validado', ok: !!upload?.valid },
    { label: 'Pelo menos 1 tag', ok: tagList.length > 0 },
    { label: 'Descrição com 100+ caracteres', ok: metadata.description.trim().length >= 100 },
  ];

  return (
    <div className="page-inner">
      <div className="page-title">
        <h1>{draftId ? 'Continuar rascunho' : isNewVersion ? 'Nova versão do dataset' : 'Submeter dataset'}</h1>
        <p>Preenche os metadados, associa sensores e carrega o ficheiro CSV</p>
      </div>
      {isNewVersion && (
        <div className="info-banner" style={{ marginBottom: 16 }}>
          <strong>Atenção: publicar uma nova versão apaga a certificação e as reviews anteriores deste dataset.</strong>
        </div>
      )}

      <div className="wizard-steps">
        {STEPS.map((label, index) => {
          const value = index + 1;
          return (
            <div className={`wizard-step ${step === value ? 'active' : ''} ${step > value ? 'done' : ''}`} key={label}>
              <span className="step-circle">{step > value ? <Check size={13} /> : value}</span>
              <span>{label}</span>
              {index < STEPS.length - 1 && <span className="step-line" />}
            </div>
          );
        })}
      </div>

      {error && <pre className="notice error" role="alert">{error}</pre>}
      {saveMessage && <p className="notice success" role="status">{saveMessage}</p>}

      <div className="wizard-layout">
        <Panel className="wizard-main">
          {step === 1 && (
            <div className="form">
              <span className="section-label">INFORMAÇÃO GERAL</span>
              <div className="grid-two">
                <label>Nome do dataset<input value={metadata.name} onChange={e => updateMetadata('name', e.target.value)} required /></label>
                <label>Versão (dataset_version)<input value={metadata.dataset_version} onChange={e => updateMetadata('dataset_version', e.target.value)} /></label>
              </div>
              <label>
                Descrição
                <textarea value={metadata.description} onChange={e => updateMetadata('description', e.target.value)} maxLength={1000} required />
                <span className={`small ${metadata.description.length < 100 ? 'orange' : 'muted'}`}>
                  {metadata.description.length} / 1000
                  {metadata.description.length < 100 ? ` · faltam ${100 - metadata.description.length} caracteres para continuar (mín. 100)` : ' · OK'}
                </span>
              </label>
              <div className="grid-three">
                <div>
                  <span className="field-label">Visibilidade</span>
                  <div className="segmented">
                    <button className={metadata.visibility === 'publico' ? 'active' : ''} onClick={() => updateMetadata('visibility', 'publico')}>Público</button>
                    <button className={metadata.visibility === 'privado' ? 'active' : ''} onClick={() => updateMetadata('visibility', 'privado')}>Privado</button>
                  </div>
                </div>
                <label className={metadata.visibility === 'publico' ? 'disabled-field' : ''}>Preço (€)<input type="number" min="0" step="0.01" value={metadata.visibility === 'publico' ? '0' : metadata.price} disabled={metadata.visibility === 'publico'} onChange={e => updateMetadata('price', e.target.value)} /><span className="muted small">Só para datasets privados</span></label>
                <label>Sample rate (Hz)<input type="number" min="0" step="0.001" value={metadata.sample_rate} onChange={e => updateMetadata('sample_rate', e.target.value)} /></label>
              </div>
              <span className="section-label">DISPOSITIVO E AQUISIÇÃO</span>
              <div className="grid-two">
                <label>Modelo do dispositivo<input value={metadata.device_model} onChange={e => updateMetadata('device_model', e.target.value)} /></label>
                <div>
                  <span className="field-label">Conexão</span>
                  <div className="segmented">
                    <button className={metadata.connection === 'wired' ? 'active' : ''} onClick={() => updateMetadata('connection', 'wired')}>Wired</button>
                    <button className={metadata.connection === 'wireless' ? 'active' : ''} onClick={() => updateMetadata('connection', 'wireless')}>Wireless</button>
                  </div>
                </div>
              </div>
              <div className="row end">
                <button className="btn primary" disabled={!metadata.name.trim() || metadata.description.length < 100} onClick={() => setStep(2)}>Continuar</button>
              </div>
            </div>
          )}

          {step === 2 && (
            <div className="form">
              <span className="section-label">SENSORES</span>
              <p className="muted small">Indica no campo de detalhes os canais do CSV associados a cada sensor.</p>
              <div className="sensor-table">
                <div className="sensor-head"><span>Modelo</span><span>Posição</span><span>Detalhes</span><span /></div>
                {sensors.map((sensor, index) => (
                  <div className="sensor-row" key={index}>
                    <input value={sensor.model} onChange={e => updateSensor(index, 'model', e.target.value)} placeholder="RPLIDAR A2M8" />
                    <input value={sensor.position} onChange={e => updateSensor(index, 'position', e.target.value)} placeholder="topo / frontal" />
                    <input value={sensor.details} onChange={e => updateSensor(index, 'details', e.target.value)} placeholder="360°, 12 m" />
                    <button className="icon-btn" onClick={() => setSensors(current => current.length > 1 ? current.filter((_, i) => i !== index) : current)} aria-label="Remover sensor"><Trash2 size={14} /></button>
                  </div>
                ))}
              </div>
              <button className="btn ghost sm" onClick={() => setSensors(current => [...current, { model: '', position: '', details: '' }])}><Plus size={14} /> Adicionar sensor</button>
              <div className="row end">
                <button className="btn ghost" onClick={() => setStep(1)}>Voltar</button>
                <button className="btn primary" disabled={!hasSensor} onClick={() => setStep(3)}>Continuar</button>
              </div>
            </div>
          )}

          {step === 3 && (
            <div className="form">
              <span className="section-label">FICHEIRO DE DADOS</span>
              <p className="muted small">Primeira coluna <code>timestamp</code>, separador vírgula e UTF-8.</p>
              <form onSubmit={validateCsv} className="upload-form">
                <label className="file-drop">
                  <FileText size={18} className="blue" />
                  <input name="file" type="file" accept=".csv,text/csv" required />
                </label>
                <button className="btn primary" disabled={busy}>{busy ? 'A validar…' : 'Validar CSV'}</button>
              </form>
              {upload?.valid && (
                <div className="notice success">
                  <strong>CSV válido</strong>
                  <p>{upload.total_rows ?? (upload.metrics.rows as number)} linhas · qualidade Q {upload.quality}</p>
                  {upload.warnings.map(warning => <p key={warning}>Aviso: {warning}</p>)}
                  <details><summary>Pré-visualizar amostra</summary><pre>{JSON.stringify(upload.preview_json, null, 2)}</pre></details>
                </div>
              )}
              <div className="row end">
                <button className="btn ghost" onClick={() => setStep(2)}>Voltar</button>
                <button className="btn primary" disabled={!upload?.valid} onClick={() => setStep(4)}>Continuar</button>
              </div>
            </div>
          )}

          {step === 4 && (
            <div className="form">
              <span className="section-label">PUBLICAÇÃO</span>
              <div className="checklist">
                {checklist.map(item => (
                  <div className={`checklist-item ${item.ok ? 'ok' : ''}`} key={item.label}>
                    <span className="check-box">{item.ok && <Check size={12} />}</span>
                    <span>{item.label}</span>
                  </div>
                ))}
              </div>
              <Checkbox checked={realData} onChange={setRealData} label="Declaro que os dados foram recolhidos por robôs reais e não são simulados." />
              <div className="row end">
                <button className="btn ghost" onClick={() => setStep(3)}>Voltar</button>
                <button className="btn primary" disabled={busy || !realData || !readyToPublish} onClick={publish}>{busy ? 'A publicar…' : 'Publicar dataset'}</button>
              </div>
            </div>
          )}
        </Panel>

        <aside className="wizard-side">
          <Panel title="Checklist de publicação" subtitle="Obrigatório para publicar">
            <div className="checklist">
              {checklist.map(item => (
                <div className={`checklist-item ${item.ok ? 'ok' : ''}`} key={item.label}>
                  <span className="check-box">{item.ok && <Check size={12} />}</span>
                  <span>{item.label}</span>
                </div>
              ))}
            </div>
          </Panel>
          <Panel title="Tags" subtitle="Ajudam os investigadores a encontrar o dataset">
            <div className="dataset-tags">{tagList.map(tag => <Pill key={tag} tone="blue">{tag}</Pill>)}</div>
            <input
              placeholder="Adicionar tag…"
              onKeyDown={e => {
                if (e.key === 'Enter') { e.preventDefault(); addTag(e.currentTarget.value); e.currentTarget.value = ''; }
              }}
            />
            <p className="muted small">Enter para adicionar</p>
          </Panel>
          <Panel title="Visibilidade do dataset">
            <p className="muted small">Público — visível no catálogo e nos rankings.</p>
            <p className="muted small">Privado — apenas por pedido de acesso.</p>
            <div className="pref-row">
              <div><strong>Aceitar pedidos de acesso</strong><span className="muted small">Só se aplica a datasets privados</span></div>
              <Toggle checked={metadata.visibility === 'privado' && acceptRequests} onChange={setAcceptRequests} disabled={metadata.visibility === 'publico'} label="Aceitar pedidos de acesso" />
            </div>
          </Panel>
          <div className="row">
            {!isNewVersion && <Link className="btn ghost block" to="/contributor/drafts">Os meus rascunhos</Link>}
            <button className="btn ghost block" disabled={busy} onClick={() => void saveDraft()}>{busy ? 'A guardar…' : 'Guardar rascunho'}</button>
            <button className="btn primary block" disabled={busy || !realData || !readyToPublish} onClick={publish}>{id ? 'Publicar nova versão' : 'Publicar dataset'}</button>
          </div>
        </aside>
      </div>
    </div>
  );
}

import { useState, type FormEvent } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { post } from './api';
import { Empty, RequireUser, useUser } from './common';

type UploadResult = {
  token: string | null;
  valid: boolean;
  errors: { line: number; column: string | null; message: string }[];
  warnings: string[];
  preview_json: unknown;
  quality: number;
  metrics: Record<string, unknown>;
};

export function UploadWizard() {
  const user = useUser();
  const navigate = useNavigate();
  const { id } = useParams();
  const [step, setStep] = useState(1);
  const [metadata, setMetadata] = useState({
    name: '', dataset_version: 'v1.0', description: '', visibility: 'publico',
    price: '0', sample_rate: '', device_model: '', connection: 'wired', tags: '',
  });
  const [sensors, setSensors] = useState([{ model: '', position: '', details: '' }]);
  const [upload, setUpload] = useState<UploadResult | null>(null);
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);

  function updateMetadata(field: string, value: string) {
    setMetadata(current => ({ ...current, [field]: value }));
  }
  function updateSensor(index: number, field: string, value: string) {
    setSensors(current => current.map((sensor, i) => i === index ? { ...sensor, [field]: value } : sensor));
  }

  async function validateCsv(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setBusy(true);
    setError('');
    try {
      const result = await post<UploadResult>('/datasets/upload', new FormData(e.currentTarget));
      setUpload(result);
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
        ...metadata,
        price: metadata.visibility === 'publico' ? 0 : Number(metadata.price),
        sample_rate: metadata.sample_rate ? Number(metadata.sample_rate) : null,
        tags: metadata.tags.split(',').map(tag => tag.trim()).filter(Boolean),
        sensors: sensors.filter(sensor => sensor.model.trim() && sensor.position.trim()),
        upload_token: upload.token,
      };
      const result = await post<{dataset_id: number}>(id ? `/datasets/${id}/version` : '/datasets', payload);
      navigate(`/datasets/${result.dataset_id}`);
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : 'Falha na publicação.');
    } finally {
      setBusy(false);
    }
  }

  if (!user?.roles.includes('contribuidor')) {
    return <RequireUser><section><h1>Submeter dataset</h1><Empty>Esta ação requer o papel Contribuidor.</Empty></section></RequireUser>;
  }

  return (
    <section>
      <h1>{id ? 'Nova versão do dataset' : 'Submeter dataset'}</h1>
      <div className="steps">
        {[1, 2, 3, 4].map(value => <span className={step === value ? 'active' : ''} key={value}>{value}</span>)}
      </div>
      {error && <pre className="notice error" role="alert">{error}</pre>}

      {step === 1 && <div className="form"><h2>1. Informação</h2><label>Nome<input value={metadata.name} onChange={e => updateMetadata('name', e.target.value)} required /></label><label>Versão<input value={metadata.dataset_version} onChange={e => updateMetadata('dataset_version', e.target.value)} /></label><label>Descrição<textarea value={metadata.description} onChange={e => updateMetadata('description', e.target.value)} required /></label><div className="grid-two"><label>Visibilidade<select value={metadata.visibility} onChange={e => updateMetadata('visibility', e.target.value)}><option value="publico">Público</option><option value="privado">Privado</option></select></label><label>Preço (€)<input type="number" min="0" step="0.01" value={metadata.visibility === 'publico' ? '0' : metadata.price} disabled={metadata.visibility === 'publico'} onChange={e => updateMetadata('price', e.target.value)} /></label></div><div className="grid-two"><label>Sample rate (Hz)<input type="number" min="0" step="0.001" value={metadata.sample_rate} onChange={e => updateMetadata('sample_rate', e.target.value)} /></label><label>Dispositivo<input value={metadata.device_model} onChange={e => updateMetadata('device_model', e.target.value)} /></label></div><label>Conexão<select value={metadata.connection} onChange={e => updateMetadata('connection', e.target.value)}><option value="wired">Wired</option><option value="wireless">Wireless</option></select></label><label>Tags (separadas por vírgula)<input value={metadata.tags} onChange={e => updateMetadata('tags', e.target.value)} /></label><button disabled={!metadata.name.trim() || metadata.description.length < 100} onClick={() => setStep(2)}>Continuar</button></div>}

      {step === 2 && <div className="form"><h2>2. Sensores</h2>{sensors.map((sensor, index) => <div className="grid-two" key={index}><label>Modelo<input value={sensor.model} onChange={e => updateSensor(index, 'model', e.target.value)} /></label><label>Posição<input value={sensor.position} onChange={e => updateSensor(index, 'position', e.target.value)} /></label><label>Detalhes<input value={sensor.details} onChange={e => updateSensor(index, 'details', e.target.value)} /></label></div>)}<div className="row"><button className="secondary" onClick={() => setSensors(current => [...current, { model: '', position: '', details: '' }])}>Adicionar sensor</button><button className="secondary" onClick={() => setStep(1)}>Voltar</button><button onClick={() => setStep(sensors.some(s => s.model.trim() && s.position.trim()) ? 3 : 2)}>Continuar</button></div></div>}

      {step === 3 && <div className="form"><h2>3. Ficheiro CSV</h2><p>Primeira coluna <code>timestamp</code>, separador vírgula e UTF-8.</p><form onSubmit={validateCsv}><label>Ficheiro CSV<input name="file" type="file" accept=".csv,text/csv" required /></label><button disabled={busy}>{busy ? 'A validar…' : 'Validar CSV'}</button></form>{upload?.valid && <div className="notice success"><strong>CSV válido</strong><p>{upload.metrics.rows as number} linhas · qualidade Q {upload.quality}</p>{upload.warnings.map(warning => <p key={warning}>Aviso: {warning}</p>)}</div>}<div className="row"><button className="secondary" onClick={() => setStep(2)}>Voltar</button><button disabled={!upload?.valid} onClick={() => setStep(4)}>Continuar</button></div></div>}

      {step === 4 && <div className="form"><h2>4. Publicação</h2><div className="notice success"><strong>Checklist</strong><p>Metadados completos</p><p>CSV validado</p><p>Sensor associado</p><p>Tag associada</p></div><label><input type="checkbox" /> Declaro que os dados são reais e não simulados.</label><div className="row"><button className="secondary" onClick={() => setStep(3)}>Voltar</button><button disabled={busy} onClick={publish}>{busy ? 'A publicar…' : 'Publicar dataset'}</button></div></div>}
    </section>
  );
}

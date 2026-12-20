import '@testing-library/jest-dom/vitest';
import { describe, expect, it, vi } from 'vitest';
import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { MemoryRouter, Route, Routes } from 'react-router-dom';
import { Empty, RatingPill, ReviewGauge, StatCard, Tabs, UserContext } from '../common';
import { UploadWizard } from '../Upload';
import { api } from '../api';

vi.mock('../api', async importOriginal => {
  const actual = await importOriginal<typeof import('../api')>();
  return { ...actual, api: vi.fn(), post: vi.fn(), put: vi.fn(), remove: vi.fn() };
});

describe('Core UI components (qualitative/quantitative ratings, gauge, tabs, empty)', () => {
  it('RatingPill renders qualitative label + comma decimal value on -1 to +1 scale', () => {
    const { rerender } = render(<RatingPill value={0.67} />);
    expect(screen.getByText('BOM · 0,67')).toBeInTheDocument();

    rerender(<RatingPill value={0} />);
    expect(screen.getByText('NEUTRA · 0,00')).toBeInTheDocument();

    rerender(<RatingPill value={-0.8} />);
    expect(screen.getByText('MAU · -0,80')).toBeInTheDocument();

    rerender(<RatingPill value={null} />);
    expect(screen.getByText('Sem avaliações')).toBeInTheDocument();
  });

  it('ReviewGauge renders MAU/BOM labels and numeric mean without any Confidence Index', () => {
    const { rerender, container } = render(<ReviewGauge value={0.67} count={3} good={2} neutral={1} bad={0} />);
    expect(screen.getByText('MAU')).toBeInTheDocument();
    expect(screen.getByText('BOM')).toBeInTheDocument();
    expect(screen.getByText('0,67')).toBeInTheDocument();
    expect(screen.queryByText(/confiança/i)).not.toBeInTheDocument();
    expect(container.querySelector('.review-gauge-marker.marker-green')).toBeInTheDocument();

    rerender(<ReviewGauge value={null} count={0} />);
    expect(container.querySelector('.review-gauge.is-empty')).toBeInTheDocument();
    expect(container.querySelector('.review-gauge-marker')).not.toBeInTheDocument();
  });

  it('Tabs switches active tab cleanly', () => {
    const onChange = vi.fn();
    render(
      <Tabs
        active="pendente"
        onChange={onChange}
        items={[
          { key: 'pendente', label: 'Pendentes', count: 2 },
          { key: 'aprovado', label: 'Aprovados', count: 5 },
        ]}
      />,
    );
    fireEvent.click(screen.getByRole('tab', { name: /Aprovados/ }));
    expect(onChange).toHaveBeenCalledWith('aprovado');
  });

  it('pre-fills dataset metadata, tags and sensors when starting a new version', async () => {
    vi.mocked(api).mockResolvedValue({
      dataset_id: 1,
      name: 'Dataset de teste',
      dataset_version: 'v1.2',
      description: 'Uma descrição já existente com mais de cem caracteres para facilitar uma nova versão deste dataset Argus.',
      visibility: 'privado',
      price: '5.00',
      sample_rate: '100.000',
      device_model: 'Robot X',
      connection: 'wireless',
      tags: ['imu', 'lidar'],
      sensors: [{ model: 'IMU X', position: 'frontal', details: 'ax, ay' }],
    });
    const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
    render(
      <QueryClientProvider client={client}>
        <UserContext.Provider value={{ user_id: 3, nome: 'Rui', email: 'rui@example.test', roles: ['contribuidor'], flags: [], affiliation: null }}>
          <MemoryRouter initialEntries={['/upload/1']}>
            <Routes><Route path="/upload/:id" element={<UploadWizard />} /></Routes>
          </MemoryRouter>
        </UserContext.Provider>
      </QueryClientProvider>,
    );

    await waitFor(() => expect(screen.getByLabelText('Nome do dataset')).toHaveValue('Dataset de teste'));
    expect(screen.getByLabelText('Versão (dataset_version)')).toHaveValue('v1.2');
    expect(screen.getByRole('textbox', { name: /Descrição/ })).toHaveValue('Uma descrição já existente com mais de cem caracteres para facilitar uma nova versão deste dataset Argus.');
    expect(screen.getByLabelText('Modelo do dispositivo')).toHaveValue('Robot X');
    expect(screen.getByText('imu')).toBeInTheDocument();
    expect(screen.getByText('lidar')).toBeInTheDocument();

    fireEvent.click(screen.getByRole('button', { name: 'Continuar' }));
    expect(screen.getByPlaceholderText('RPLIDAR A2M8')).toHaveValue('IMU X');
    expect(screen.getByPlaceholderText('topo / frontal')).toHaveValue('frontal');
  });

  it('StatCard and Empty render expected content', () => {
    render(
      <>
        <StatCard label="Datasets" value={12} delta="publicados" />
        <Empty>Sem resultados.</Empty>
      </>,
    );
    expect(screen.getByText('Datasets')).toBeInTheDocument();
    expect(screen.getByText('12')).toBeInTheDocument();
    expect(screen.getByText('Sem resultados.')).toBeInTheDocument();
  });
});

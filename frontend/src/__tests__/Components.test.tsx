import '@testing-library/jest-dom/vitest';
import { describe, expect, it, vi } from 'vitest';
import { fireEvent, render, screen } from '@testing-library/react';
import { Empty, RatingPill, ReviewGauge, StatCard, Tabs } from '../common';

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

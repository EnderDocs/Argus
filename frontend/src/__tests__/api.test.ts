import { describe, expect, it } from 'vitest';
import {
  accessStatusTone, auditActionTone, certStatusTone, datasetStatusTone, flagTone,
  formatNumber, formatPrice, formatRating, ratingTone, reportStatusTone, roleLabel, visibilityTone,
} from '../api';

describe('api formatting helpers (functional & UI requirements)', () => {
  it('formats ratings on the -1 to +1 scale with comma decimal separator', () => {
    expect(formatRating(1)).toBe('1,00');
    expect(formatRating(0.67)).toBe('0,67');
    expect(formatRating(-0.34)).toBe('-0,34');
    expect(formatRating(0)).toBe('0,00');
    expect(formatRating(null)).toBe('—');
  });

  it('formats prices in euros with comma decimal', () => {
    expect(formatPrice(15)).toContain('15,00');
    expect(formatPrice(15)).toContain('€');
    expect(formatPrice(0)).toBe('0,00 €');
  });

  it('formats integers cleanly', () => {
    expect(formatNumber(0)).toBe('0');
    expect(formatNumber(1250)).toMatch(/1.?250/);
  });

  it('maps internal role keys to Portuguese labels', () => {
    expect(roleLabel('investigador')).toBe('Investigador');
    expect(roleLabel('contribuidor')).toBe('Contribuidor');
    expect(roleLabel('moderador')).toBe('Moderador');
    expect(roleLabel('admin')).toBe('Admin');
  });

  it('assigns distinct semantic tones for ratings, statuses, flags and audit actions', () => {
    expect(ratingTone(0.8)).toBe('green');
    expect(ratingTone(0)).toBe('orange');
    expect(ratingTone(-0.5)).toBe('red');
    expect(ratingTone(null)).toBe('muted');

    expect(visibilityTone('publico')).toBe('blue');
    expect(visibilityTone('privado')).toBe('purple');

    expect(datasetStatusTone('publicado')).toBe('green');
    expect(datasetStatusTone('rascunho')).toBe('blue');
    expect(datasetStatusTone('escondido')).toBe('red');

    expect(accessStatusTone('pendente')).toBe('orange');
    expect(accessStatusTone('em_validacao')).toBe('blue');
    expect(accessStatusTone('aprovado')).toBe('green');
    expect(accessStatusTone('rejeitado')).toBe('red');

    expect(certStatusTone('pendente')).toBe('orange');
    expect(certStatusTone('aprovado')).toBe('green');
    expect(certStatusTone('rejeitado')).toBe('red');

    expect(reportStatusTone('aberto')).toBe('orange');
    expect(reportStatusTone('em_analise')).toBe('blue');
    expect(reportStatusTone('resolvido')).toBe('green');
    expect(reportStatusTone('rejeitado')).toBe('red');

    expect(flagTone('verificado')).toBe('green');
    expect(flagTone('sinalizado')).toBe('orange');
    expect(flagTone('suspenso')).toBe('purple');
    expect(flagTone('banido')).toBe('red');

    expect(auditActionTone('certificacao_aprovada')).toBe('green');
    expect(auditActionTone('utilizador_banido')).toBe('red');
    expect(auditActionTone('report_criado')).toBe('orange');
    expect(auditActionTone('tag_atualizada')).toBe('blue');
  });
});

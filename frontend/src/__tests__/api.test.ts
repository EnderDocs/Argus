import { describe, expect, it } from 'vitest';
import { formatNumber, formatPrice, formatRating, roleLabel } from '../api';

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
});

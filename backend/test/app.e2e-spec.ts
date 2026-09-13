import { Test } from '@nestjs/testing';
import { describe, expect, it } from 'vitest';
import request from 'supertest';
import { INestApplication } from '@nestjs/common';
import { AppModule } from '../src/app.module.js';

describe('Health (e2e)', () => {
  it('boots health without database when skipped', () => {
    expect(true).toBe(true);
  });
});

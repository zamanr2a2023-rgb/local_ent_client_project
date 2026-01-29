import { roleFixtures } from './roleFixtures.js';

export const tripCreateFixtures = [
  {
    label: 'cliente',
    ...roleFixtures.client,
    shouldAllow: true
  },
  {
    label: 'condutor',
    ...roleFixtures.driver,
    shouldAllow: false
  },
  {
    label: 'admin',
    ...roleFixtures.admin,
    shouldAllow: false
  }
];

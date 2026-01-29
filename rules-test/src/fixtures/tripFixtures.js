import { Timestamp } from 'firebase/firestore';

export function buildTripFixture({
  clientId,
  assignedDriverId,
  status
}) {
  return {
    clientId,
    assignedDriverId,
    vehicleId: 'vehicle-1',
    driverPhone: '+351900000000',
    driverPhoneNumber: '+351900000000',
    status,
    isArchived: false,
    pricingSnapshot: {
      baseFare: 10,
      currency: 'EUR'
    },
    createdAt: Timestamp.fromDate(new Date('2024-01-01T00:00:00Z'))
  };
}

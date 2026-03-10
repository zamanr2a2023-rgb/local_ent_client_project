import { HttpsError } from "firebase-functions/v2/https";

import { normalizeReminderOffsetsForWrite } from "./buildRecurringReservationFunctions";

function assert(condition: boolean, message: string): void {
  if (!condition) {
    throw new Error(message);
  }
}

function expectThrows(fn: () => unknown, message: string): void {
  try {
    fn();
    throw new Error("Expected function to throw.");
  } catch (error) {
    assert(error instanceof HttpsError, message);
  }
}

function testAcceptsBoundaryValues(): void {
  const result = normalizeReminderOffsetsForWrite([1, 60, 60, 15]);
  assert(
    JSON.stringify(result) === JSON.stringify([60, 15, 1]),
    "Expected normalized reminder offsets [60, 15, 1].",
  );
}

function testRejectsValuesAboveSixty(): void {
  expectThrows(
    () => normalizeReminderOffsetsForWrite([61]),
    "Expected HttpsError for offsets above 60.",
  );
}

function testRejectsMoreThanFiveUniqueValues(): void {
  expectThrows(
    () => normalizeReminderOffsetsForWrite([60, 50, 40, 30, 20, 10]),
    "Expected HttpsError for more than five unique offsets.",
  );
}

function testUsesDefaultWhenValueIsMissing(): void {
  const result = normalizeReminderOffsetsForWrite(undefined);
  assert(
    JSON.stringify(result) === JSON.stringify([30]),
    "Expected default reminder offset [30] when input is missing.",
  );
}

function main(): void {
  testAcceptsBoundaryValues();
  testRejectsValuesAboveSixty();
  testRejectsMoreThanFiveUniqueValues();
  testUsesDefaultWhenValueIsMissing();
  // eslint-disable-next-line no-console
  console.log("buildRecurringReservationFunctions reminder offset tests passed.");
}

main();

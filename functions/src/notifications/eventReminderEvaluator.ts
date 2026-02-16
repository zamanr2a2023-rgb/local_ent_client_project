import * as logger from "firebase-functions/logger";
import * as admin from "firebase-admin";

export const EVENT_REMINDER_WINDOW_MINUTES = 30;
export const EVENT_REMINDER_SECOND_WINDOW_MINUTES = 15;

export type ScheduledEventSnapshot = {
  targetType?: string;
  targetId?: string;
  title?: string;
  message?: string;
  scheduledAt?: admin.firestore.Timestamp;
  status?: string;
  reminder30SentAt?: admin.firestore.Timestamp;
  reminder15SentAt?: admin.firestore.Timestamp;
  createdByAdminId?: string;
};

export type EventReminderEvaluation = {
  scheduledAt: Date | null;
  diffMinutes: number | null;
  shouldSend30: boolean;
  shouldSend15: boolean;
  title: string;
  body: string;
};

export function evaluateEventReminder(params: {
  event: ScheduledEventSnapshot;
  now: Date;
  context: { eventId: string };
}): EventReminderEvaluation {
  const { event, now, context } = params;
  const scheduledAt = event.scheduledAt?.toDate?.() ?? null;
  const title = event.title ?? "Evento agendado";
  const body = event.message ?? "Tens um evento agendado em breve.";

  if (!scheduledAt) {
    logger.debug("Scheduled event evaluation skipped (missing date).", {
      ...context,
    });
    return {
      scheduledAt: null,
      diffMinutes: null,
      shouldSend30: false,
      shouldSend15: false,
      title,
      body,
    };
  }

  const diffMinutes = (scheduledAt.getTime() - now.getTime()) / (1000 * 60);
  if (diffMinutes <= 0) {
    logger.debug("Scheduled event evaluation skipped (already due).", {
      ...context,
      diffMinutes,
    });
    return {
      scheduledAt,
      diffMinutes,
      shouldSend30: false,
      shouldSend15: false,
      title,
      body,
    };
  }

  const shouldSend30 =
    diffMinutes <= EVENT_REMINDER_WINDOW_MINUTES &&
    diffMinutes > EVENT_REMINDER_SECOND_WINDOW_MINUTES &&
    !event.reminder30SentAt;
  const shouldSend15 =
    diffMinutes <= EVENT_REMINDER_SECOND_WINDOW_MINUTES &&
    !event.reminder15SentAt;

  logger.debug("Scheduled event reminder evaluation complete.", {
    ...context,
    diffMinutes,
    shouldSend30,
    shouldSend15,
  });

  return {
    scheduledAt,
    diffMinutes,
    shouldSend30,
    shouldSend15,
    title,
    body,
  };
}

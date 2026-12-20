const switchedOn = new Date(2026, 0, 1, 12, 22);

export const periodMinutes = 60;

const pad = (value: number) => String(value).padStart(2, "0");

export function clock(locale: string, minutesSinceOn: number) {
  const date = new Date(switchedOn.getTime() + minutesSinceOn * 60_000);
  const parts = new Intl.DateTimeFormat(locale, { hour: "numeric", minute: "2-digit" }).formatToParts(date);
  return {
    datetime: `${pad(date.getHours())}:${pad(date.getMinutes())}`,
    dayPeriod: parts.find((part) => part.type === "dayPeriod")?.value ?? "",
    time: parts
      .filter((part) => part.type !== "dayPeriod")
      .map((part) => part.value)
      .join("")
      .trim(),
  };
}

export const isTenMinuteMark = (minutesSinceOn: number) => (switchedOn.getMinutes() + minutesSinceOn) % 10 === 0;

export const durations = { hour: 60, until: 38, manual: null } as const;

export const finishPosition = (minutes: null | number) => `${((minutes ?? periodMinutes) / periodMinutes) * 100}%`;

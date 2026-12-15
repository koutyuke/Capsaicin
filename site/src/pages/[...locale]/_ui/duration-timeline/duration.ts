// デモの時刻はすべて、スリープ防止をオンにした 12:22 から何分後かで表す。
const start = new Date(2026, 0, 1, 12, 22);

const pad = (value: number) => String(value).padStart(2, "0");

export function clock(locale: string, minutes: number) {
  const date = new Date(start.getTime() + minutes * 60_000);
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

// 選択肢ごとの終了時刻。時間指定なしは終わりがないので null にする。
export const durations = { hour: 60, until: 38, manual: null } as const;

// 終了のラベルの位置を、1 時間を 100% とした割合で返す。時間指定なしのラベルは 1 時間の位置に置く。
export const position = (minutes: null | number) => `${((minutes ?? 60) / 60) * 100}%`;

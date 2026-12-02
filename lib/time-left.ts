/** Short "time left" label: days up to two weeks, then weeks, then months. */
export function formatTimeLeft(days: number): string {
  if (days <= 14) return `${days} ${days === 1 ? 'day' : 'days'} left`
  if (days < 60) {
    const weeks = Math.round(days / 7)
    return `${weeks} weeks left`
  }
  const months = Math.round(days / 30)
  return `${months} months left`
}

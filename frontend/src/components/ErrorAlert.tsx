import { ApiError } from "../api/client"

type Props = {
  error: unknown
  onDismiss?: () => void
}

export function ErrorAlert({ error, onDismiss }: Props) {
  if (error == null) return null

  const dismissBtn = onDismiss ? (
    <button type="button" className="alert__dismiss btn btn-ghost-inline" onClick={onDismiss}>
      Dismiss
    </button>
  ) : null

  if (error instanceof ApiError && error.errors.length > 0) {
    return (
      <div className="alert alert--error" role="alert" aria-live="polite">
        <div className="alert__header">
          <strong className="alert__title">Something went wrong</strong>
          {dismissBtn}
        </div>
        <ul className="alert__list">
          {error.errors.map((e, i) => (
            <li key={`${e.code}-${i}`}>
              {e.field ? <span className="alert__field">{e.field}: </span> : null}
              {e.title}
            </li>
          ))}
        </ul>
      </div>
    )
  }

  if (error instanceof Error) {
    return (
      <div className="alert alert--error" role="alert" aria-live="polite">
        <div className="alert__header">
          <p className="alert__single">{error.message}</p>
          {dismissBtn}
        </div>
      </div>
    )
  }

  return (
    <div className="alert alert--error" role="alert" aria-live="polite">
      <div className="alert__header">
        <p className="alert__single">An unexpected error occurred.</p>
        {dismissBtn}
      </div>
    </div>
  )
}

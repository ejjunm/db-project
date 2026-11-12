// Common page heading: optional breadcrumb, English eyebrow, title, one-line description, actions on the right.
export default function PageHeader({ breadcrumb, eyebrow, title, description, actions }) {
  return <>
    {breadcrumb && <nav className="breadcrumb" aria-label="현재 위치">{breadcrumb}</nav>}
    <div className="page-header">
      <div>{eyebrow && <p className="eyebrow">{eyebrow}</p>}<h1>{title}</h1>{description && <p className="page-description">{description}</p>}</div>
      {actions && <div className="header-actions">{actions}</div>}
    </div>
  </>
}

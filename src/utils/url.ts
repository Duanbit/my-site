const BASE = import.meta.env.BASE_URL.replace(/\/$/, '');

/** 给站内路径加上部署前缀，例如 /about -> /my-site/about */
export function withBase(path: string = '/'): string {
  if (/^https?:\/\//.test(path) || path.startsWith('mailto:')) return path;
  return `${BASE}/${String(path).replace(/^\//, '')}`;
}
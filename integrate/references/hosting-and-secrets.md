# Low-Cost Hosting Split & Secret Hygiene

## Default Hosting Decision Matrix (Zero Cold Starts)

| Workload | Default Target | Why |
| --- | --- | --- |
| Next.js `web/` frontend | **Vercel** or **Cloudflare Workers (`@opennextjs/cloudflare`)** | Edge delivery; CF Workers avoids Vercel Pro seat/bandwidth costs on commercial/high-SEO sites |
| Stateless TypeScript API + light DB | **Cloudflare Workers (Hono) + D1 + R2 + Queues** | Included in $5/mo Workers Paid, <5ms startup, zero VPS |
| Object storage / uploads / DB backups | **Cloudflare R2** | 10 GB free, $0 egress; replaces local SeaweedFS/MinIO |
| Always-on Python / FastAPI / Celery / Strapi / Postgres / static IP | **Single consolidated Dokploy VPS** (e.g., an existing VPS or OCI Always Free) behind **Cloudflare Tunnel** | 0ms cold starts, <1ms local DB, static outbound IP for B2B suppliers |

*Avoid Google Cloud Run (`min-instances=0`) or Render free tier for user-facing apps where 2-60s cold starts degrade UX.*

## Consolidated VPS Co-Hosting Checklist
- Dedicated `/opt/<project>/` or Dokploy project with its own Postgres container (do not merge DBs across unrelated products).
- Explicit `mem_limit` on every container.
- Route HTTP/HTTPS through **Cloudflare Tunnel (`cloudflared`)** or Dokploy Traefik; gate internal `/ops` or admin desks with **Cloudflare Access**.
- Register Postgres/MariaDB in the nightly `pg_dump | zstd` -> **Cloudflare R2** backup job.

# caddy-custom

Image Docker [Caddy](https://caddyserver.com) construite avec [xcaddy](https://github.com/caddyserver/xcaddy) et les plugins suivants :

| Plugin | Module Caddy | Rôle |
|---|---|---|
| [caddy-dns/ovh](https://github.com/caddy-dns/ovh) | `dns.providers.ovh` | Challenge ACME DNS-01 via l'API OVH (certificats wildcard) |
| [oltdaniel/caddy-ipinfo-free](https://github.com/oltdaniel/caddy-ipinfo-free) | `http.handlers.ipinfo-free` | Géolocalisation IP (pays, ASN) avec les bases gratuites ipinfo.io |
| [sablierapp/sablier-caddy-plugin](https://github.com/sablierapp/sablier-caddy-plugin) | `http.handlers.sablier` | Démarrage à la demande des conteneurs avec [Sablier](https://github.com/sablierapp/sablier) |

## Image

```
ghcr.io/loorisr/caddy-custom:latest
```

Plateformes : `linux/amd64`, `linux/arm64`.

Tags publiés :

- `latest` : dernier build
- `v2.x.y` : version de Caddy incluse
- `build-<empreinte>` : identifie une combinaison exacte de Caddy et des plugins

## Mises à jour automatiques

Le workflow [`build.yml`](.github/workflows/build.yml) tourne **chaque lundi à 04:17 UTC**. Il récupère :

- la dernière version de chaque plugin sur le proxy Go,
- le digest des images officielles `caddy:2` et `caddy:2-builder`.

Ces versions sont combinées avec le contenu du `Dockerfile` pour calculer une empreinte. Si l'image `build-<empreinte>` existe déjà sur GHCR, rien n'est fait. Sinon l'image est construite et poussée. Le résumé de chaque exécution affiche les versions utilisées.

Le build se lance aussi :

- à chaque push sur `main` qui modifie le `Dockerfile` ou le workflow,
- manuellement depuis l'onglet **Actions** (option « force » pour reconstruire même sans changement).

## Utilisation

```yaml
services:
  caddy:
    image: ghcr.io/loorisr/caddy-custom:latest
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
      - "443:443/udp"
    environment:
      OVH_ENDPOINT: ovh-eu
      OVH_APPLICATION_KEY: ...
      OVH_APPLICATION_SECRET: ...
      OVH_CONSUMER_KEY: ...
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile:ro
      - caddy_data:/data
      - caddy_config:/config

volumes:
  caddy_data:
  caddy_config:
```

Exemple de certificat wildcard avec OVH :

```caddyfile
*.example.com {
	tls {
		dns ovh {
			endpoint {env.OVH_ENDPOINT}
			application_key {env.OVH_APPLICATION_KEY}
			application_secret {env.OVH_APPLICATION_SECRET}
			consumer_key {env.OVH_CONSUMER_KEY}
		}
	}
}
```

Pour la configuration de `ipinfo-free` et `sablier`, voir la documentation de chaque plugin (liens ci-dessus).

## Build local

```sh
docker build -t caddy-custom .
docker run --rm caddy-custom caddy list-modules | grep -Ei 'ovh|ipinfo|sablier'
```

Les versions des plugins et de Caddy peuvent être fixées :

```sh
docker build \
  --build-arg CADDY_VERSION=2.11 \
  --build-arg OVH_VERSION=v1.1.0 \
  --build-arg IPINFO_VERSION=v0.2.0 \
  --build-arg SABLIER_VERSION=v1.0.2 \
  -t caddy-custom .
```

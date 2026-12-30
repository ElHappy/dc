# dc

Atajo de `docker compose` para cualquier proyecto: elige proyecto, carpeta,
variables (puertos, etc.) y `.env` por ti.

## Requisitos

- `bash`, `git` y Docker con `docker compose`.

## Instalación

```bash
git clone https://github.com/ElHappy/dc.git ~/.local/share/dc
chmod +x ~/.local/share/dc/dc
mkdir -p ~/.local/bin
ln -s ~/.local/share/dc/dc ~/.local/bin/dc
```

`~/.local/bin` debe estar en tu `PATH` **antes** de `/usr/bin`, porque Linux ya
trae un `dc` (calculadora) que este reemplaza:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Si ya tenías una función o alias `dc` en `~/.bashrc`, bórralo: tiene prioridad
sobre el script. Luego abre una terminal nueva y verifica con `dc --help`.

### Actualizar

```bash
cd ~/.local/share/dc && git pull
```

### Desinstalar

```bash
rm ~/.local/bin/dc
rm -rf ~/.local/share/dc
```

## Qué debe tener tu proyecto

```
mi-proyecto/
├── docker/docker-compose.yml   # obligatorio (o compose.yaml / docker-compose.yml en la raíz)
├── .env                        # opcional; se pasa con --env-file
└── .dc                         # opcional; perfiles
```

Sin `.dc` basta con pararte en el proyecto y correr `dc`; el nombre de compose
sale de la carpeta.

### Empezar desde el ejemplo

[`ejemplo/`](ejemplo) trae un `docker/docker-compose.yml` (Postgres y Redis),
un `.dc` y un `.env.example`. Desde la raíz de tu proyecto, si aún no tiene
compose ni `.dc`:

```bash
cp -rn ~/.local/share/dc/ejemplo/. .
cp -n .env.example .env
```

`-n` evita sobrescribir archivos que ya tengas, como un `.env`. Los puertos del
ejemplo solo se abren en `127.0.0.1`.

Cambia `miapp` en `.dc` por un nombre único, ajusta los servicios y corre `dc`.

### El archivo `.dc`

Necesitas uno para llamar al proyecto por nombre desde cualquier carpeta, fijar
variables o tener varios entornos en el mismo repo. Una línea por perfil:

```
# nombre[,alias...]  [VARIABLE=valor ...]
tienda,store    DB_PORT=5432 REDIS_PORT=6379 APP_TYPE=tienda
herramientas    DB_PORT=5433 REDIS_PORT=6380 APP_TYPE=herramientas
```

- La primera línea es el perfil por defecto.
- El nombre es el de compose (`-p`).
- Las variables se exportan antes de llamar a compose; úsalas en tu
  `docker-compose.yml`, p. ej. `"${DB_PORT}:5432"`. Los valores no llevan
  espacios ni comillas.
- Se lee como texto, no se ejecuta. No puede definir `PATH`, `HOME`, `XDG_*`,
  `LD_*`, `BASH_ENV` ni `DOCKER_*`. Aun así, revisa el `.dc` y el compose de un repo ajeno.

## Uso

```
dc [<subcomando>] [<proyecto>] [args...]
```

| Ejemplo | Hace |
|---|---|
| `dc` | `up -d` del proyecto donde estás parado |
| `dc up herramientas` | Levanta ese perfil |
| `dc logs store -f` | Logs de la tienda |
| `dc down tienda` | La baja |

Por nombre se busca primero en el proyecto actual y luego en los `.dc` de
`~/www/*/` (cambia la carpeta con `DC_ROOT`). Si el nombre se repite, gana el
primero en orden alfabético.

Si el nombre es también un servicio del proyecto actual, gana el servicio.

Dentro de un worktree se usa su compose. Si no tiene `.dc` o `.env`, se usan los
del repo principal.

## Pruebas

```bash
./test.sh
```

## Licencia

[MIT](LICENSE)

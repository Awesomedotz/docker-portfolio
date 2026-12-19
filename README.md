# Portfolio Website in Docker

**Module 04 | Docker & Containerization | Level: Beginner**

My personal portfolio website, packaged as a Docker image and run as a container with Docker Compose. The site is plain HTML, CSS and JavaScript, served by Nginx.

## Objectives

1. Understand containers vs virtual machines, Docker architecture, images, containers, and Dockerfile optimization.
2. Learn Docker commands, container networking, volumes, persistent data, environment variables, and Docker Compose.
3. Containerize a web application: Source Code, Dockerfile, Image, Container, Docker Compose, Running Application.

## What is in this repo

| File | Purpose |
|---|---|
| `mypage.html` | Home page of the portfolio |
| `Work.html` | Work page with galleries and experience timeline |
| `images/` | Images used on the Work page |
| `Dockerfile` | Instructions for building the image |
| `.dockerignore` | Keeps unneeded files out of the image |
| `docker-compose.yml` | Runs the container with one command |

## The Dockerfile

```dockerfile
FROM nginx:alpine
COPY mypage.html /usr/share/nginx/html/index.html
COPY mypage.html /usr/share/nginx/html/mypage.html
COPY Work.html /usr/share/nginx/html/Work.html
COPY Work.html /usr/share/nginx/html/work.html
COPY images /usr/share/nginx/html/images
```

- `FROM nginx:alpine` starts from the small Alpine version of the official Nginx image, so the final image stays light.
- The home page is copied as `index.html` because Nginx serves that file when someone opens the plain address.
- The Work page is copied under two names because file names inside a Linux container are case sensitive.
- There is no `CMD` line, because the Nginx image already starts the web server by itself.

### Optimization choices

- Small base image (`nginx:alpine`)
- A `.dockerignore` file that excludes `.git`, `README.md`, `screenshots` and `.env`
- Only the files the site needs are copied into the image

## Docker Compose

```yaml
services:
  web:
    build: .
    container_name: portfolio
    ports:
      - "8080:80"
    environment:
      - SITE_NAME=Gbenga Samuel Portfolio
    volumes:
      - site-data:/data
    restart: unless-stopped

volumes:
  site-data:
```

- **Ports:** `8080:80` forwards port 8080 on my laptop to port 80 inside the container.
- **Environment variable:** `SITE_NAME` shows how settings are passed in from outside. A static site does not read it, so it only demonstrates the mechanism. Real secrets would go in a `.env` file that is listed in `.gitignore` and `.dockerignore`.
- **Volume:** `site-data` is storage managed by Docker and mounted at `/data`. It outlives the container.
- **Restart policy:** `unless-stopped` brings the container back automatically after Docker or the computer restarts.
- **Networking:** Compose puts all services on one network automatically, so containers can reach each other by service name.

## How to run it

Requires Docker Desktop.

```
git clone https://github.com/Awesomedotz/docker-portfolio.git
cd docker-portfolio
docker compose up -d --build
```

Then open http://localhost:8080.

To stop and remove the container (the volume is kept):

```
docker compose down
```

## What I did, step by step

1. Installed Docker Desktop and confirmed it with `docker --version` and `docker run hello-world`.
2. Wrote the Dockerfile and `.dockerignore`.
3. Built the image with `docker build -t gbenga-portfolio .`
4. Started a container with `docker run -d -p 8080:80 --name portfolio gbenga-portfolio` and checked it with `docker ps`.
5. Opened the site at `http://localhost:8080` and read the access log with `docker logs portfolio`.
6. Stopped and removed that container (`docker stop`, `docker rm`), then moved the same setup into `docker-compose.yml` and started it with `docker compose up -d --build`.
7. Added an environment variable and a volume, then tested them.

## Testing environment variables and volumes

```
docker exec portfolio printenv SITE_NAME
docker exec portfolio sh -c "echo 'saved in a volume' > /data/note.txt"
docker compose down
docker compose up -d
docker exec portfolio cat /data/note.txt
```

The first command printed the site name, so the container received the variable. After `docker compose down` deleted the container and `docker compose up -d` created a new one, the last command still printed `saved in a volume`. That shows data in a volume survives the container being removed, while anything stored only inside a container is lost.

## Screenshots

| Screenshot | File |
|---|---|
| Docker installed and hello-world working | `screenshots/01-docker-hello-world.png` |
| Image built | `screenshots/02-docker-build.png` |
| Container running (`docker ps`) | `screenshots/03-docker-ps.png` |
| Portfolio in the browser at localhost:8080 | `screenshots/04-site-localhost.png` |
| Container logs showing requests | `screenshots/05-docker-logs.png` |
| Docker Compose running (`docker compose ps`) | `screenshots/06-compose-ps.png` |
| Environment variable and volume test | `screenshots/07-volume-test.png` |

## Challenges and fixes

| Problem | Cause | Fix |
|---|---|---|
| `docker` was not recognized in PowerShell | Docker was not installed yet | Installed Docker Desktop and checked with `docker --version` |
| Logs showed only startup messages | No one had visited the site yet | Opened the site in a browser, then ran `docker logs` again |
| Possible name and port clash when moving to Compose | The container started by hand already used the name `portfolio` and port 8080 | Ran `docker stop portfolio` and `docker rm portfolio` before `docker compose up` |
| Docker was off after restarting my PC | Docker Desktop was not running yet | Opened Docker Desktop, waited for the engine to start, then ran `docker compose ps` |

## Key learnings

- A virtual machine carries a whole operating system, while a container shares the host's, so containers are lighter and start faster.
- An image is a read-only template, and a container is a running copy of it. One image can start many containers.
- Order the Dockerfile so rarely changing steps come first, because Docker caches each layer.
- Data inside a container is lost when it is deleted, so anything important belongs in a volume.
- Secrets belong in environment variables or a `.env` file that is kept out of Git and out of the image, never in the Dockerfile.
- Docker Compose turns a long `docker run` command into one file and one command.

## Contact

awesomedotisreal@gmail.com

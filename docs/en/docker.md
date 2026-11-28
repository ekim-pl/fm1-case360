# Run with Docker

## 1. Install and start Docker

On Windows or macOS, install and start Docker Desktop. On Linux, use Docker
Desktop or Docker Engine with the Docker Compose plugin. On Windows, select
Linux containers. The image targets `linux/amd64`. ARM hosts need amd64
emulation. The configurator requires a browser with WebGL support.
[Get Docker](https://docs.docker.com/get-started/get-docker/),
[install Compose](https://docs.docker.com/compose/install/).

Check that the Docker server is running and Compose is available.

```sh
docker version
docker compose version
```

## 2. Download the project from GitHub

Sign in to GitHub with an account that can access
[ekim-pl/fm1-case360](https://github.com/ekim-pl/fm1-case360). Choose one method.

- **ZIP.** Select **Code → Download ZIP**, extract the archive, and open a
  terminal in the extracted directory containing `compose.yaml`.
- **Git.** Clone the repository over HTTPS using your GitHub credentials.

  ```sh
  git clone https://github.com/ekim-pl/fm1-case360.git
  cd mvave-fm1-case360
  ```

- **GitHub CLI.** Sign in if needed, then clone the repository.
  [GitHub CLI reference](https://cli.github.com/manual/gh_repo_clone).

  ```sh
  gh auth login
  gh repo clone ekim-pl/fm1-case360
  cd mvave-fm1-case360
  ```

## 3. Build the image and open the configurator

Run Compose in the directory containing `compose.yaml`.

```sh
docker compose up --build
```

The first build requires internet access and can take a few minutes.
The image includes Python, OpenSCAD, OrcaSlicer 2.4.2 and Anycubic Slicer Next
2.0.0.6 for the Anycubic Kobra S1, and Snapmaker Orca 2.4.1 for the Snapmaker U1 and Artisan.
All three slicers supply PLA and PETG profiles for printer-specific exports.

When the terminal prints `FM-1 configurator`, open
[http://127.0.0.1:18766/](http://127.0.0.1:18766/). Compose publishes the port
on the local machine. Use **Print project** to download printer-specific 3MF
projects or a universal ZIP. See [Configure and download](quick-start.md).

## Stop, update, and view logs

- Press `Ctrl+C` to stop the foreground process, or run `docker compose down`
  from the project directory to stop and remove the container.
- To run in the background, use `docker compose up --build -d`. Check the
  container with `docker compose ps` and view recent logs with
  `docker compose logs --tail=50 case360`.
- After updating with `git pull` or downloading a new ZIP, rerun
  `docker compose up --build` from the updated directory.
- If port 18766 is in use, set `FM1_PORT=18767` in a `.env` file next to
  `compose.yaml`, restart Compose, and open
  [http://127.0.0.1:18767/](http://127.0.0.1:18767/).

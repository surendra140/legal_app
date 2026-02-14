Legal App — repository overview

This repository contains a Ruby on Rails legal application (expected) and a CI/CD setup using GitHub Actions, Docker, and Kubernetes manifests. This README describes the current repository layout, how the CI/CD is configured, and the next actions required to make the pipeline functional.


Repository layout (important files)

- `.github/workflows/workflow.yml`
  - GitHub Actions workflow that runs tests on push/pull requests and builds/pushes images + deploys on the `production` branch.
- `Dockerfile`
  - Dockerfile used to build the application image. The workflow is configured to use this path.
- `k8s/deployment.yaml`
  - Kubernetes Deployment manifest (deployment name: `legal-app-deployment`, container name: `rails-app`). Includes a livenessProbe on `/health`.
- `k8s/service.yaml`
  - Kubernetes Service manifest (type: LoadBalancer). Maps external port 80 to container port 3000.

Required GitHub Actions secrets (add these before a deploy will succeed)

The workflow expects the following repository secrets to be configured in GitHub (Settings -> Secrets -> Actions). Add them to the repository that contains this workflow.

- `DOCKER_USER` — Username for the container registry (Docker Hub) or your registry username. If you use GitHub Container Registry (GHCR) with a token, you can set `DOCKER_USER` to `github` or your GitHub username as appropriate.
- `DOCKER_PASS` — Password or token for the container registry (Docker Hub password or a personal access token / CR_PAT for GHCR). The workflow uses these to log in to the registry.
- `KUBECONFIG` — Base64-encoded kubeconfig file for the Kubernetes cluster that the CI will deploy to. This allows the workflow to set `kubectl` context and apply manifests. (See PowerShell/gh CLI examples below to create and set this secret.)
- `RAILS_MASTER_KEY` — Rails credentials master key used by the application in production.
- `SECRET_KEY_BASE` — Rails `SECRET_KEY_BASE` for production.
- `DATABASE_URL` — Production database connection string (if your deployment requires it).


How to add secrets (GitHub web UI)

1. Go to your repository on GitHub.
2. Click Settings -> Secrets and variables -> Actions.
3. Click "New repository secret" and add the secret `Name` and `Value`.

Add `KUBECONFIG` as a single value containing the base64-encoded contents of your kubeconfig file (see PowerShell step below to encode).

How to add secrets using `gh` (GitHub CLI) from PowerShell

1. Install GitHub CLI and authenticate: `gh auth login`.
2. Example PowerShell steps to add secrets:

```powershell
# Encode kubeconfig file to base64
$kubeB64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes('C:\path\to\kubeconfig'))
# Set KUBECONFIG secret using gh CLI
gh secret set KUBECONFIG --body $kubeB64 --repo <owner>/<repo>

# Set other secrets (interactive example)
gh secret set DOCKER_USER --body 'my-docker-username' --repo <owner>/<repo>
gh secret set DOCKER_PASS --body 'my-docker-password-or-token' --repo <owner>/<repo>
# Set Rails secrets
gh secret set RAILS_MASTER_KEY --body '<your_master_key>' --repo <owner>/<repo>
gh secret set SECRET_KEY_BASE --body '<your_secret_key_base>' --repo <owner>/<repo>
```

Notes about `KUBECONFIG`:
- The workflow expects a kubeconfig that can authenticate to your cluster. Storing a base64-encoded kubeconfig as a secret is common. You can also choose a different approach (service account token, cloud provider integration) and then set the corresponding secret names and update the workflow accordingly.

How the workflow uses these secrets

- `DOCKER_USER` / `DOCKER_PASS` are used by `docker/login-action` to authenticate to the registry.
- `KUBECONFIG` is passed to `azure/k8s-set-context` to set the `kubectl` context (the action used in the workflow). The action expects a kubeconfig value.
- `RAILS_MASTER_KEY`, `SECRET_KEY_BASE`, and `DATABASE_URL` should be provided as environment variables in your production deployment (via `k8s` secrets or CI-driven config maps). The repo does not store production secrets in plain text.

How to get started locally (quick)

1) Discovery commands (run from repo root):

```powershell
# Show current branch and remotes
git branch --show-current; git remote -v

# Look for Rails app files
Get-ChildItem -Path . -Recurse -Include Gemfile,Gemfile.lock,Rakefile -File
Get-ChildItem -Path . -Recurse -Include app,config,spec,test -Directory
```

2) If the Rails app is present in a subdirectory (e.g., `backend/`), either move it to repo root or update `.github/workflows/workflow.yml` to use `working-directory` for Ruby/bundle/rspec steps and set the Docker `context` appropriately (the workflow currently uses `Docker/Dockerfile` as the `file:` path).

3) Build the docker image locally (only useful if app and gems are present):

```powershell
docker build -f Docker/Dockerfile -t local/legal-app:dev .
```

4) Run tests locally (requires Ruby & bundler installed and app present):

```powershell
bundle install
bundle exec rails db:prepare RAILS_ENV=test
bundle exec rspec
```

5) Validate Kubernetes manifests (requires `kubectl`):

```powershell
kubectl apply --dry-run=client -f k8s/deployment.yaml
```

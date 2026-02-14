Short guide: repository secrets used by CI/CD

This project uses a few repository secrets in GitHub Actions. Add these in your repository settings -> Secrets and variables -> Actions (or use the GitHub CLI).

Required secrets

- CI_POSTGRES_PASSWORD
  - Purpose: password for the ephemeral Postgres service used by the `test` job in CI.
  - Notes: must match the POSTGRES_PASSWORD value used by the service in `.github/workflows/workflow.yml`.

- DOCKER_USER and DOCKER_PASS
  - Purpose: DockerHub credentials used by the `deploy` job to log in and push images.
  - Notes: create a Docker Hub account and generate an access token if you prefer tokens instead of your account password.

- KUBECONFIG
  - Purpose: kubeconfig file contents used by the `deploy` job to set kubectl context and apply manifests.
  - Notes: this should contain the kubeconfig YAML (multi-line). Keep it limited to the permissions needed by CI (deploy only) and store it as a repository or organization secret.

How to add secrets via the GitHub web UI (recommended for beginners)

1. Go to your repository on github.com.
2. Click Settings -> Secrets and variables -> Actions.
3. Click "New repository secret".
4. Enter the secret name (e.g. CI_POSTGRES_PASSWORD) and the value, then click "Add secret".

How to add secrets using the GitHub CLI (PowerShell examples)

- Set CI_POSTGRES_PASSWORD (generate a random password first or copy one you already have):

```powershell
# generate a random 24-char password (PowerShell)
$pw = -join ((48..57) + (65..90) + (97..122) | Get-Random -Count 24 | ForEach-Object {[char]$_})
# set it as a repo secret (prompts for login if needed)
gh secret set CI_POSTGRES_PASSWORD --body $pw
```

- Set DockerHub credentials (use a token if possible):

```powershell
gh secret set DOCKER_USER --body "my-docker-username"
gh secret set DOCKER_PASS --body "<your-docker-password-or-token>"
```

- Set KUBECONFIG (PowerShell - read file contents and set as secret):

```powershell
# Replace path\to\kubeconfig with your local file path
$k = Get-Content path\to\kubeconfig -Raw
gh secret set KUBECONFIG --body $k
```




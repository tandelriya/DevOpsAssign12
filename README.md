# DevOps Assignment — Merged Project

This archive merges your uploaded project (`DevOpsAssign12-ITB735`) with additional DevOps scaffold content:
- Terraform for AWS EC2 (manager + worker)
- Ansible playbooks to install Docker and init/join Docker Swarm
- Dockerfile and docker-compose (Django + PostgreSQL)
- A minimal Django app preconfigured to use PostgreSQL by default
- GitHub Actions workflow skeleton
- Helper scripts and a detailed README (this file)

## Structure after extraction
- `original_project/` — files from your uploaded zip (unchanged)
- `scaffold/terraform/` — Terraform configs
- `scaffold/ansible/` — Ansible inventory & playbooks
- `scaffold/docker/` — Dockerfile & docker-compose.yml
- `scaffold/django_app/` — Django project (PostgreSQL by default)
- `scaffold/.github/workflows/` — CI skeleton
- `scaffold/scripts/bootstrap.sh` — helper instructions

## How to run locally (recommended for development)
### Option A — Run Django locally (without Docker)
1. Install Python 3.11+ and create a virtual environment:
   ```bash
   cd scaffold/django_app
   python3 -m venv venv
   source venv/bin/activate
   pip install -r requirements.txt
   ```
2. Adjust database settings:
   - By default the Django app is configured for PostgreSQL. For a quick local run you can:
     - Install PostgreSQL and create a DB/user matching the env vars in `scaffold/docker/docker-compose.yml`, or
     - Edit `scaffold/django_app/main_project/settings.py` to use sqlite:
       ```python
       DATABASES = {
           'default': {
               'ENGINE': 'django.db.backends.sqlite3',
               'NAME': BASE_DIR / 'db.sqlite3',
           }
       }
       ```
3. Run migrations and start server:
   ```bash
   python manage.py migrate
   python manage.py runserver 0.0.0.0:8000
   ```
4. Visit http://127.0.0.1:8000

### Option B — Run with Docker Compose (Django + PostgreSQL)
1. From the `scaffold` folder:
   ```bash
   cd scaffold
   docker compose up --build
   ```
2. This will build the `web` service and spin up `postgres`. Database credentials are in `docker/docker-compose.yml`.
3. After containers start, run migrations inside the web container:
   ```bash
   docker compose exec web python manage.py migrate
   ```
4. Visit http://localhost:8000

## Deploy to AWS (outline)
1. Configure AWS CLI: `aws configure`
2. Edit `scaffold/terraform/variables.tf` or supply `-var 'key_name=YOUR_KEY'`
3. Run Terraform:
   ```bash
   cd scaffold/terraform
   terraform init
   terraform apply -var 'key_name=YOUR_KEY_NAME'
   ```
4. Update `scaffold/ansible/inventory.ini` with the public IPs Terraform outputs.
5. Run Ansible playbooks from a machine with SSH access to the instances:
   ```bash
   ansible-playbook -i scaffold/ansible/inventory.ini scaffold/ansible/install-docker.yml
   ansible-playbook -i scaffold/ansible/inventory.ini scaffold/ansible/swarm-init.yml
   ```

## Security note
- **Do not** commit private keys or secrets. Use environment variables or GitHub Secrets for CI.
- The scaffold is for educational use and should be hardened before production.

## Next steps I can help with
- Merge specific files from `original_project/` into the `scaffold/` structure if you want a flattened layout.
- Replace sqlite/postgres default or add env-based switching.
- Create a `.code-workspace` for VS Code and add helpful VS Code tasks/launch configs.

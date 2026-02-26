# Deploy E-vote Secure to AWS EC2

This guide walks you through deploying the app to your EC2 instance (e.g. **63.182.24.24**) using Docker. Your GitHub repo: [e-voting](https://github.com/FarrougAbderrahmane/e-voting.git).

---

## 1. AWS security group (open ports)

In the EC2 console, open the **Security group** attached to your instance and add **Inbound rules** so the server can receive traffic:

| Type   | Port | Source    | Note        |
|--------|------|-----------|-------------|
| HTTP   | 80   | 0.0.0.0/0 | Web app     |
| SSH    | 22   | Your IP   | To connect  |
| Custom | 8000 | 0.0.0.0/0 | Django admin (optional) |

Save the rules.

---

## 2. Connect to your EC2 instance

Use SSH with the key you chose when creating the instance (replace with your key path and user if different):

```bash
ssh -i "path/to/your-key.pem" ec2-user@63.182.24.24
```

- **Amazon Linux 2**: user is usually `ec2-user`
- **Ubuntu**: user is usually `ubuntu`

If you use a different key or user, adjust the command.

---

## 3. Install Docker and Docker Compose on EC2

On the EC2 instance, run:

```bash
# Option A: use the project script (after you clone the repo)
cd /home/ec2-user
git clone https://github.com/FarrougAbderrahmane/e-voting.git
cd e-voting
chmod +x deploy/ec2-setup.sh
./deploy/ec2-setup.sh
# Then log out and log back in (or run: newgrp docker)
```

**Option B – manual (Amazon Linux 2):**

```bash
sudo yum update -y
sudo yum install -y docker
sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -aG docker ec2-user
# Install Docker Compose plugin
sudo mkdir -p /usr/local/lib/docker/cli-plugins
sudo curl -sSL "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/lib/docker/cli-plugins/docker-compose
sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
```

Log out and log back in so the `docker` group is applied.

---

## 4. Push your code to GitHub

From your **local** project (E-vote-secure-master), if the repo is still empty:

```powershell
cd c:\Users\user\Desktop\E-vote-secure-master
git remote add origin https://github.com/FarrougAbderrahmane/e-voting.git
git branch -M main
git push -u origin main
```

If you already have another remote, use it and push to `main` (or the branch you use).

---

## 5. Configure the app on EC2 for production

SSH into EC2 again, then:

```bash
cd /home/ec2-user/e-voting   # or wherever you cloned
```

**A) Environment for Docker Compose (project root)**

Create a `.env` in the **project root** so the backend accepts your server IP:

```bash
cp .env.production.example .env
nano .env   # or vi
```

Set your EC2 IP (or domain):

```env
ALLOWED_HOSTS=63.182.24.24,localhost,127.0.0.1,backend
CORS_ALLOWED_ORIGINS=http://63.182.24.24,http://localhost
```

**B) Backend `.env` (secrets and options)**

```bash
cp Backend/.env.production.example Backend/.env
nano Backend/.env
```

Set at least:

- `SECRET_KEY` – long random string (e.g. `openssl rand -base64 32` on the server).
- `DEBUG=False`
- `ALLOWED_HOSTS=63.182.24.24,localhost,127.0.0.1`
- `CORS_ALLOWED_ORIGINS=http://63.182.24.24`
- `FRONTEND_URL=http://63.182.24.24`
- Optionally email (EMAIL_HOST_USER, EMAIL_HOST_PASSWORD) if you use invitations.

Save and exit.

---

## 6. Run the app with Docker

On EC2:

```bash
cd /home/ec2-user/e-voting
docker compose up -d --build
```

Wait until all services are up. Then:

- **App:** http://63.182.24.24  
- **Django admin:** http://63.182.24.24:8000/admin  

Create an admin user:

```bash
docker compose exec backend python manage.py createsuperuser
```

---

## 7. Updates (after you change code)

On EC2:

```bash
cd /home/ec2-user/e-voting
git pull
docker compose up -d --build
```

If you use Jenkins, it can run these commands for you (see Jenkins section below).

---

## Quick reference

| Step              | Where   | Action |
|-------------------|--------|--------|
| Open ports        | AWS EC2 | Security group: 80, 22, (8000) |
| Connect           | Your PC | `ssh -i key.pem ec2-user@63.182.24.24` |
| Install Docker    | EC2    | Run `deploy/ec2-setup.sh` or manual steps |
| Push code         | Your PC | `git push origin main` |
| Configure         | EC2    | Root `.env` + `Backend/.env` (production) |
| Run               | EC2    | `docker compose up -d --build` |
| Create admin      | EC2    | `docker compose exec backend python manage.py createsuperuser` |

---

## Jenkins (optional – won’t change your code)

Jenkins only **builds** and **deploys** your app; it does not modify your source code. The repo includes a **Jenkinsfile** that:

1. Checks out the code from GitHub.
2. Builds the Docker images (to verify the project builds).
3. Optionally deploys to EC2 (e.g. SSH + `git pull` + `docker compose up -d --build`).

To use it:

- Install Jenkins (on your PC, on another server, or on the same EC2).
- Create a **Pipeline** job, point it to your repo and the Jenkinsfile.
- For the deploy step, configure Jenkins with SSH credentials to your EC2 (key or user/password).

Details are in the **Jenkinsfile** comments. You can start with only the build stage and add deploy later.

# Jenkins CI/CD (optional)

Jenkins **does not change your code**. It only:

1. **Checkout** – gets the latest code from GitHub  
2. **Build** – runs `docker compose build` to verify the project builds  
3. **Deploy** (optional) – SSHs to your EC2 and runs `git pull` + `docker compose up -d --build`

So your repository code stays as-is; Jenkins just automates build and deploy.

---

## Quick setup

1. **Install Jenkins** (on your PC, a server, or an EC2 instance).  
   [https://www.jenkins.io/doc/book/installing/](https://www.jenkins.io/doc/book/installing/)

2. **Install on the Jenkins server:**
   - Docker (so the build stage can run `docker compose build`)
   - Plugin: **Pipeline**, and **SSH Agent** (for the deploy stage)

3. **New Pipeline job:**
   - **Pipeline** → Definition: **Pipeline script from SCM**
   - SCM: **Git** → Repo: `https://github.com/FarrougAbderrahmane/e-voting.git`
   - Script Path: `Jenkinsfile`
   - Save

4. **Run the job**  
   The first two stages (Checkout + Build) run. Deploy is skipped unless you enable it.

---

## Enabling deploy to EC2

1. In Jenkins: **Manage Jenkins** → **Credentials** → add **SSH Username with private key**  
   - ID: `ec2-ssh-key` (or set `EC2_SSH_CREDENTIAL_ID` in the job)  
   - Use the same `.pem` key you use to SSH to EC2  

2. In the **Pipeline** job → **Configure** → **Pipeline** → add **Environment** (or use global env):
   - `DEPLOY_ENABLED` = `true`
   - `EC2_HOST` = `63.182.24.24`
   - `EC2_USER` = `ec2-user` (or `ubuntu` for Ubuntu AMI)
   - `EC2_REPO_PATH` = path to repo on EC2 (e.g. `e-voting` or `/home/ec2-user/e-voting`)

3. On EC2, the repo must already be cloned and configured (see [DEPLOY-AWS.md](DEPLOY-AWS.md)).  
   Jenkins will only run `git pull` and `docker compose up -d --build` in that folder.

After that, each pipeline run can build and deploy to AWS without touching your application code.

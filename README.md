# Task 2 — Jenkins CI/CD on **Azure Free Tier**

This repository completes **Task 2** using **Jenkins + Docker** on an **Azure Free Tier** VM. It contains:
- A working **Jenkinsfile** (declarative pipeline).
- A tiny **Node.js** app container.
- An **Azure bootstrap script** that installs Jenkins + Docker on Ubuntu.

> Target repo path you asked for: **saeedzawarudo-afk/Task2** (see push commands below).

---

## A. Create the free-tier Azure VM

**What Azure gives you (as of 2025-08):**
- **12 months** of free services + **$200 credit for 30 days**.
- **Virtual Machines (Linux/Windows):** up to **750 hours/month** on burstable sizes (e.g., **B1s**, **B2ats v2** [AMD], **B2pts v2** [Arm]).
- Managed disks (e.g., **P6 64GiB**) included in free account allowances.
*(Always check the Azure “Free services” page for current limits.)*

**Steps (Portal):**
1. Go to the **Azure Portal** → **Create a resource** → **Virtual machine**.
2. **Basics:**
   - **Subscription:** your Free Account subscription
   - **Resource group:** `task2-rg`
   - **VM name:** `task2-jenkins`
   - **Region:** any region with free-tier capacity (e.g., East US/West US/West Europe/…)
   - **Image:** **Ubuntu 22.04 LTS**
   - **Size:** **B1s** (or **B2ats v2**/**B2pts v2** if available)
   - **Authentication:** SSH key (recommended) or password
3. **Disks:** Standard SSD (e.g., **P6 64 GiB**).
4. **Networking:** Ensure **Public IP** is assigned. **Create new NSG** if needed.
5. **Inbound port rules:** Allow **SSH (22)**. You can add Jenkins (8080) and App (3000) now or later.
6. **Review + Create**.

**Open ports in the NSG** (if you didn’t at creation time):
- TCP **8080** (Jenkins) — ideally limit to your IP for security.
- TCP **3000** (demo app).

---

## B. Bootstrap Jenkins + Docker on the VM

SSH into the VM:
```bash
ssh -i <your-key>.pem azureuser@<PUBLIC_IP>
```

Upload and run the bootstrap script (or copy/paste its content from `scripts/azure-setup-jenkins.sh`):
```bash
chmod +x azure-setup-jenkins.sh
./azure-setup-jenkins.sh
```

The script:
- Adds **2 GB swap** (helps B1s).
- Installs **OpenJDK 17**, **Docker Engine**, and **Jenkins**.
- Adds user `jenkins` to the `docker` group and restarts services.

Finish the Jenkins setup:
```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```
Open **http://<PUBLIC_IP>:8080**, paste the password, **Install suggested plugins**, and create the admin user.

---

## C. Create the Jenkins Pipeline job

1. In Jenkins: **New Item → Pipeline →** name it `Task2`.
2. **Pipeline script from SCM**:
   - SCM: **Git**
   - **Repository URL:** `https://github.com/saeedzawarudo-afk/Task2.git`
   - **Branch:** `main`
   - **Script Path:** `Jenkinsfile`
3. **Triggers** (no inbound webhooks needed): **Poll SCM** with `H/2 * * * *`.

---

## D. What the pipeline does

- **Build**: `docker build` the Node app (`Dockerfile`) → image tag `task2/node-app:${BUILD_NUMBER}`.
- **Test**: quick smoke test.
- **Deploy**: restarts the container `task2_app` on **port 3000**.

Visit **http://<PUBLIC_IP>:3000** → you should see: **“Hello from Jenkins on Azure!”**

---

## E. Push this to your GitHub repo (`saeedzawarudo-afk/Task2`)

```bash
# From inside this folder after unzipping
git init
git add .
git commit -m "Task 2: Jenkins CI/CD on Azure Free Tier"
git branch -M main
git remote add origin https://github.com/saeedzawarudo-afk/Task2.git
git push -u origin main
```

> If the repo already exists with other files, `git pull --rebase origin main` first, resolve any conflicts, then push.

---

## F. Cost & safety notes

- **Stay within free limits** (750 VM hours/mo on eligible sizes; small managed disks). Stop/delete when not in use.
- Restrict **8080/3000** to your IP in the **NSG** for security.
- Keep **OS and Jenkins** updated (`apt update && apt upgrade -y`).

---

## Files in this repo

- `Jenkinsfile` – declarative pipeline (build → test → deploy)
- `Dockerfile` – builds the Node app image
- `app/app.js`, `app/package.json` – tiny Express app
- `scripts/azure-setup-jenkins.sh` – installs Jenkins + Docker + swap
- `scripts/deploy.sh` – restart the app container

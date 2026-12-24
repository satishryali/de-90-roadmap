# 🚀 90-Day Data & AI Engineering Sprint

Welcome to my 90-day upskilling repository! Over the next 90 days, I am building end-to-end data pipelines, mastering cloud data engineering on Azure and Snowflake, and developing practical AI/LLM applications—documenting every step along the way.

---

## 🛠️ Full Target Stack

- **Languages & Scripting:** Python, SQL, PL/SQL, Linux & Shell Scripting
- **Orchestration & Transformation:** Apache Airflow, dbt, Control-M
- **Big Data & Cloud Warehousing:** PySpark, Databricks, Snowflake, SAP HANA
- **Azure Data Platform:** Azure Data Factory (ADF), ADLS Gen2, Azure SQL Database
- **BI, DevOps & Ops:** Power BI, Git & GitHub, Security & Monitoring
- **AI & LLM Engineering:** Agentic Coding, LLM APIs, Embeddings & RAG, Tool-Calling Agents, AI Evaluation, Fine-Tuning

---

## 🗺️ 90-Day Learning Roadmap

### Phase 1: Foundations, Orchestration & Warehousing (Days 1–30)
- [ ] **Linux, Shell & Git:** Automate local workflows with Bash scripts and maintain clean Git branching/PR habits
- [ ] **Python & SQL:** Deepen Python OOP/logging and advanced SQL/PL-SQL query optimization
- [ ] **Apache Airflow:** Build DAGs (TaskFlow API, Sensors, Hooks, XComs) using Docker Compose and compare patterns with **Control-M**
- [ ] **Snowflake & dbt:** Build staging/mart models, tests, and incremental pipelines orchestrated by Airflow

### Phase 2: Azure Data Stack & Big Data Processing (Days 31–60)
- [ ] **Storage & Databases:** Configure **ADLS Gen2** data lake layers (Bronze/Silver/Gold) and **Azure SQL Database**
- [ ] **Azure Data Factory (ADF):** Build ingestion pipelines and triggers moving data into ADLS Gen2
- [ ] **PySpark & Databricks:** Write distributed transformations in PySpark and manage notebooks/jobs in Databricks (referencing SAP HANA/enterprise source patterns)
- [ ] **Governance & Reporting:** Implement pipeline **Security & Monitoring** and build a **Power BI** reporting layer

### Phase 3: AI Engineering & Capstone Projects (Days 61–90)
- [ ] **LLM Fundamentals & APIs:** Structured outputs, prompt engineering, token management, and AI-assisted/agentic coding workflows
- [ ] **Embeddings & RAG:** Build a document ingestion and retrieval pipeline with vector search
- [ ] **Tool-Calling Agents:** Build an AI agent capable of querying SQL databases or triggering data workflows
- [ ] **AI Evaluation & Fine-Tuning:** Measure RAG/agent accuracy with eval frameworks and explore fine-tuning fundamentals
- [ ] **Capstone Project:** End-to-end automated pipeline (Ingestion -> Databricks/dbt -> Snowflake/Azure -> Power BI + RAG Q&A layer)

---

## 📅 Daily Progress Log

| Day | Date | Module / Tool | What I Built / Learned | Code / Notes |
| :--- | :--- | :--- | :--- | :--- |
| **Day 01** | Dec 01 | Setup & Git | Created 90-day repo and mapped out full Data + AI roadmap | [Link](./01-core-engineering/) |
| **Day 02** | Dec 02 | Airflow | *In progress...* | - |

---

## 📝 Cheat Sheets & Notes
- [Airflow & Docker Setup](./cheat-sheets/)
- [PySpark & Databricks Transformations](./cheat-sheets/)
- [Azure Data Factory & ADLS Gen2 Notes](./cheat-sheets/)
- [RAG, Agents & LLM Evals Guide](./cheat-sheets/)

## Deploy with Jenkins

Jenkins runs on the homeserver. It checks out the Git commit selected by the job and deploys it only when requested and approved. It does not run a dev build, depend on the workstation, or start Airflow jobs.

| Commit contains | What Jenkins does |
| --- | --- |
| Versioned SQL in [`postgres/migrations/`](./postgres/migrations/) | Flyway applies pending PostgreSQL migrations in order and records what ran. Add a new file such as `V2__add_sales_column.sql` instead of editing an applied migration. Other SQL, including practice inserts, is not executed. |
| Tracked files in `python/` or `java/` | Jenkins uploads these files to the release directory over SSH. It installs Python dependencies into a `.venv` for that release on the target. After dependency installation and migrations succeed, it points `current` at the new release. It does not build Java, execute the files, or deploy Airflow DAGs. |

### Add a Python dependency

[`python/requirements.txt`](./python/requirements.txt) records exact package versions, including indirect dependencies. When you add or upgrade a library, update the pins, test them together on Python 3.12, and commit the manifest with the code. For example, install it in an activated local virtual environment with `python -m pip install -r python/requirements.txt` and verify with `python -m pip check`. Don't commit your `.venv` or a dump of unrelated editor and notebook packages. The homeserver installs the pinned packages from its configured package index.

### One-time setup

1. On the homeserver Jenkins controller, create an inbound node named `homeserver-deploy` with one executor, remote root `/home/jenkins/agent`, and the `roadmap-homeserver` label. Restrict it to matching labels. Save the agent secret in a file outside the repository, readable only by the account running the container (UID 1000 in the image). Set `ROADMAP_JENKINS_AGENT_SECRET_FILE` to its absolute path and run `docker compose -f deploy/jenkins-agent/compose.yaml up -d --build`. The agent uses host networking for the controller and PostgreSQL loopback endpoints. The SSH deployment account still needs Bash, tar, flock, GNU mv, and Python 3.12 with venv support.
2. Under the node's **Node Properties → Environment variables**, configure:

   | Variable | Example or purpose |
   | --- | --- |
   | `PROD_DEPLOY_ROOT` | `/srv/de-90-roadmap`, writable by the SSH account |
   | `PROD_FLYWAY_URL` | `jdbc:postgresql://127.0.0.1:15432/roadmap_prod` |
   | `DEPLOY_SSH_TARGET` | `roadmap-deploy@192.168.1.195` |
   | `DEPLOY_SSH_PORT` | Optional; defaults to `22` |

3. Install the Pipeline, Git, Credentials Binding, and SSH Agent plugins. Configure the credentials below. Scope them to the deployment job's folder rather than sharing with untrusted jobs. Keep usernames and passwords out of the JDBC URL. The PostgreSQL role needs permission to apply migrations and to create Flyway's `de90_roadmap_deploy` schema, unless an admin has already created it for that role.

   | ID | Kind and value |
   | --- | --- |
   | `roadmap-prod-postgres` | **Username with password** for the home-server migration role |
   | `roadmap-prod-ssh` | **SSH Username with private key** for the account in `DEPLOY_SSH_TARGET`; authorize its public key on the home server |
   | `roadmap-prod-known-hosts` | **Secret file** containing the home server's verified SSH `known_hosts` entry |

4. Configure the Jenkins job as **Pipeline script from SCM → Git**, with this repository, the trusted main branch, and script path `Jenkinsfile`. Don't run unreviewed branches or PRs in the production-capable job. SCM-triggered builds check out the commit but do not deploy it.

### Deploy to the homeserver

Use **Build with Parameters** and check `PROMOTE_TO_HOME_SERVER`. Verify the commit shown in the approval prompt, then select **Deploy to home server**. Jenkins deploys the same checkout even if the branch advances while the build is waiting. Without approval, the production database and active release are not touched.

### Vault and optional workstation PostgreSQL

The homeserver's [Vault stack](deploy/vault/compose.yaml) runs independently of Jenkins and PostgreSQL. Vault listens on the homeserver loopback. The [LAN HTTPS proxy](deploy/vault/compose.lan.yaml) serves [the Vault UI](https://192.168.1.195:8200/ui/) directly to clients on `192.168.1.0/24`. Trust the homeserver Vault CA certificate on each client before signing in.

To update the proxy from a trusted Git checkout, set `ROADMAP_VAULT_TLS_DIR` to the protected directory holding `server.crt` and `server.key`, then run `docker compose -f deploy/vault/compose.lan.yaml up -d`. The TLS files are not stored in Git. Updating the proxy does not restart Vault.

Use the `userpass` auth method. The `roadmap-local` login reads `secret/local/postgres`; the `roadmap-homeserver` login reads `secret/homeserver/postgres`. Git stores the [policies](deploy/vault/policies) but not login passwords, database passwords, or unseal keys. After a Vault restart, the operator must unseal it using the separately backed-up key shares before clients can read credentials.

If you want a database for your own development, sign in to Vault on your workstation and start only the PostgreSQL service. Jenkins does not use this database:

```bash
(
    set -e
    export VAULT_ADDR=https://192.168.1.195:8200
    export VAULT_CACERT="$HOME/.local/share/roadmap-vault/ca.crt"
    vault login -no-print -method=userpass username=roadmap-local
    export ROADMAP_POSTGRES_USER ROADMAP_POSTGRES_DB ROADMAP_POSTGRES_PORT ROADMAP_POSTGRES_PASSWORD
    ROADMAP_POSTGRES_USER=$(vault kv get -field=username secret/local/postgres)
    ROADMAP_POSTGRES_DB=$(vault kv get -field=database secret/local/postgres)
    ROADMAP_POSTGRES_PORT=$(vault kv get -field=port secret/local/postgres)
    ROADMAP_POSTGRES_PASSWORD=$(vault kv get -field=password secret/local/postgres)
    docker compose --project-name roadmap-dev-postgres up -d --wait postgres
)
```

On an empty volume this initializes the database and its login, not application tables. On an existing volume, updating a Vault value does not rotate the database password. The homeserver Vault secret contains the existing database login. Jenkins uses the configured `roadmap-prod-postgres` credential.

### Run from Airflow

For Python, have the Airflow **worker** resolve `current` once and use that release's interpreter and script together:

```bash
release=$(readlink -f /srv/de-90-roadmap/current)
"$release/.venv/bin/python" "$release/python/scripts/Data_load.py"
```

The worker needs read access to the release. If it runs in a container, the release must be visible at the same absolute path and the worker must have a compatible Python installation at the same base interpreter path; a virtual environment cannot be copied between different runtimes. Set job configuration and secrets separately in Airflow (for example, `config_path` and `data_folder` for the current Python scripts). For Java, Jenkins only publishes the tracked files today; this repository has no Java build manifest or packaged application yet.

After the first successful run, check `SELECT to_regclass('public.sales');` in the target database and check that the environment's `current` symlink points to the expected revision. A file preparation, dependency installation, or migration failure leaves the previous code release active. If activation fails after migrations succeeded, fix the server issue and retry the **same commit**; Flyway won't reapply migrations already recorded as successful. Database and file deployments are not a single transaction, so changes should remain compatible with the previous code release. Old release folders are retained; do not delete one that a running Airflow task is still using.

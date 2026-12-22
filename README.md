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

Jenkins deploys the Git commit selected by the job to **dev on your workstation**. A promotion build waits for you to test and approve that same commit before deploying it to **production on the home server**. Jenkins does not start Airflow jobs in either environment.

| Commit contains | What Jenkins does |
| --- | --- |
| Versioned SQL in [`postgres/migrations/`](./postgres/migrations/) | Flyway applies pending PostgreSQL migrations in order and records what ran. Add a new file such as `V2__add_sales_column.sql` instead of editing an applied migration. Other SQL, including practice inserts, is not executed. |
| Tracked files in `python/` or `java/` | Jenkins prepares the files locally for dev or uploads them over SSH for production. It installs Python dependencies into a `.venv` for that release on the target. After dependency installation and migrations succeed, it points `current` at the new release. It does not build Java, execute the files, or deploy Airflow DAGs. |

### Add a Python dependency

[`python/requirements.txt`](./python/requirements.txt) records exact package versions, including indirect dependencies. When you add or upgrade a library, update the pins, test them together on Python 3.12, and commit the manifest with the code. For example, install it in an activated local virtual environment with `python -m pip install -r python/requirements.txt` and verify with `python -m pip check`. Don't commit your `.venv` or a dump of unrelated editor and notebook packages. Jenkins reads the manifest from the same Git commit on both targets; each machine downloads the pinned packages from its configured package index.

### One-time setup

1. Run a Linux Jenkins agent on your workstation and label it `roadmap-deploy`. Install Git, Bash, `tar`, `flock`, GNU `mv`, and the [Flyway CLI](https://documentation.red-gate.com/flyway/reference/usage/command-line) on that agent. Both the agent and the home server need `python3` (use Python 3.12 with `venv` support) and access to a Python package index. If the agent runs in a container, mount the workstation's dev release directory into the container. Use a dedicated release directory with no spaces, writable by Jenkins. For production, the agent also needs OpenSSH (`ssh` and `ssh-agent`) and access to the home server's SSH and PostgreSQL endpoints, for example over your LAN or VPN. The home server needs `tar`, `flock`, and GNU `mv`.
2. Under the Jenkins agent's **Node Properties → Environment variables**, configure dev first. Add the production settings only when you are ready to promote:

   | Variable | Example or purpose |
   | --- | --- |
   | `DEV_DEPLOY_ROOT` | `/srv/de-90-roadmap-dev` on the workstation, or the equivalent mount path inside the Jenkins agent |
   | `DEV_FLYWAY_URL` | `jdbc:postgresql://localhost:5432/roadmap_dev` (use the database address **from the agent**, which may differ inside Docker) |
   | `PROD_DEPLOY_ROOT` | `/srv/de-90-roadmap` on the home server, writable by the SSH account |
   | `PROD_FLYWAY_URL` | `jdbc:postgresql://home-server:5432/roadmap_prod` (use a separate database from dev) |
   | `DEPLOY_SSH_TARGET` | `deploy@home-server` |
   | `DEPLOY_SSH_PORT` | Optional; defaults to `22` |

3. Install the Pipeline, Git, and Credentials Binding plugins and add `roadmap-dev-postgres` as a **Username with password** credential. For home-server promotion, install the SSH Agent plugin and add the credentials below. Scope them to the deployment job's folder rather than sharing with untrusted jobs. Keep usernames and passwords out of the JDBC URLs. Each DB role needs permission to apply migrations in its own database. Let it create Flyway's `de90_roadmap_deploy` schema, or have an admin create the schema owned by that role.

   | ID | Kind and value |
   | --- | --- |
   | `roadmap-prod-postgres` | **Username with password** for the home-server migration role |
   | `roadmap-prod-ssh` | **SSH Username with private key** for the account in `DEPLOY_SSH_TARGET`; authorize its public key on the home server |
   | `roadmap-prod-known-hosts` | **Secret file** containing the home server's verified SSH `known_hosts` entry |

4. Configure the Jenkins job as **Pipeline script from SCM → Git**, with this repository and script path `Jenkinsfile`. Use a branch whose pipeline changes are trusted before adding production credentials. Don't run unreviewed branches or PRs in the production-capable job. If you want dev deploys on push, configure a GitHub webhook or enable **Poll SCM** (`H/5 * * * *`); the promotion parameter defaults to off.

### Deploy and promote

1. For dev only, run the job with `PROMOTE_TO_HOME_SERVER` unchecked. Test the dev database and run jobs from your local dev release as needed. The dev-only build never uses the production credentials.
2. To promote, use **Build with Parameters** with `PROMOTE_TO_HOME_SERVER` checked. Jenkins deploys to dev and pauses. The approval prompt shows the full Git commit. Verify that this is the commit you tested (or test it now), then click **Deploy to home server**. Jenkins uses the same checkout for production, even if the branch advances while you are testing. If dev fails, or you abort or leave approval unanswered for two hours, production does not run.

### Vault and dev PostgreSQL

The homeserver's [Vault stack](deploy/vault/compose.yaml) runs independently of Jenkins and PostgreSQL. Update it from a trusted Git checkout on the homeserver with `docker compose -f deploy/vault/compose.yaml up -d`. Its API and UI bind to the homeserver loopback only. From the workstation, keep this SSH tunnel open:

```bash
ssh -N -L 8200:127.0.0.1:8200 satish@192.168.1.195
```

Use the `userpass` auth method. The `roadmap-local` login reads `secret/local/postgres`; the `roadmap-homeserver` login reads `secret/homeserver/postgres`. Git stores the [policies](deploy/vault/policies) but not login passwords, database passwords, or unseal keys. After a Vault restart, the operator must unseal it using the separately backed-up key shares before clients can read credentials.

To start a fresh dev database from the repository on your workstation, sign in to Vault and start only the PostgreSQL service:

```bash
(
    set -e
    export VAULT_ADDR=http://127.0.0.1:8200
    vault login -no-print -method=userpass username=roadmap-local
    export ROADMAP_POSTGRES_USER ROADMAP_POSTGRES_DB ROADMAP_POSTGRES_PORT ROADMAP_POSTGRES_PASSWORD
    ROADMAP_POSTGRES_USER=$(vault kv get -field=username secret/local/postgres)
    ROADMAP_POSTGRES_DB=$(vault kv get -field=database secret/local/postgres)
    ROADMAP_POSTGRES_PORT=$(vault kv get -field=port secret/local/postgres)
    ROADMAP_POSTGRES_PASSWORD=$(vault kv get -field=password secret/local/postgres)
    docker compose --project-name roadmap-dev-postgres up -d --wait postgres
)
```

On an empty volume this initializes the database and its login, not application tables. On an existing volume, updating a Vault value does not rotate the database password. Jenkins still uses its configured credentials: update `roadmap-dev-postgres` with the Vault values before running a normal dev build. The homeserver secret contains the existing database login; it does not replace or reinitialize the homeserver database.

### Run from Airflow

For Python, have the Airflow **worker** resolve `current` once and use that release's interpreter and script together:

```bash
release=$(readlink -f /srv/de-90-roadmap/current)
"$release/.venv/bin/python" "$release/python/scripts/Data_load.py"
```

The worker needs read access to the release. If it runs in a container, the release must be visible at the same absolute path and the worker must have a compatible Python installation at the same base interpreter path; a virtual environment cannot be copied between different runtimes. Set job configuration and secrets separately in Airflow (for example, `config_path` and `data_folder` for the current Python scripts). For Java, Jenkins only publishes the tracked files today; this repository has no Java build manifest or packaged application yet.

After the first successful run, check `SELECT to_regclass('public.sales');` in the target database and check that the environment's `current` symlink points to the expected revision. A file preparation, dependency installation, or migration failure leaves the previous code release active. If activation fails after migrations succeeded, fix the server issue and retry the **same commit**; Flyway won't reapply migrations already recorded as successful. Database and file deployments are not a single transaction, so changes should remain compatible with the previous code release. Old release folders are retained; do not delete one that a running Airflow task is still using.

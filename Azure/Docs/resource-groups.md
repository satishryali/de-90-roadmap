# Azure Resource Groups

## What is a resource group?

A resource group is like a folder for related Azure resources. Grouping resources makes it easier to manage them and grant access at the resource-group level. Deleting a resource group also deletes the resources inside it.

## Naming convention

Use a consistent naming pattern so you can identify the client, project, environment, and service from the resource group name. Example: `client_proj_env_service`.

## Tags

Tags are key-value labels that make resource groups easier to find. For example, apply `environment=dev` to development resource groups, then filter by that tag to see which groups belong to the development environment.

## Connect Azure Data Factory to GitHub

1. In the Azure portal, search for **Data factories** and create a factory. Enter its name and choose the resource group, region, and version.
2. Open **Git configuration** in Azure Data Factory Studio and choose **GitHub** as the repository type.
3. Choose **Use repository link** to paste the GitHub repository URL, or **Select repository** to pick it from your GitHub account. Enter the repository owner's account or organization name when prompted.

| Setting | What to enter |
| --- | --- |
| Collaboration branch | The base branch you merge feature branches into, typically `main`. Publish from this branch. |
| Publish branch | The branch where Data Factory writes generated Azure Resource Manager (ARM) templates, `adf_publish` by default. This is separate from your feature branches. |
| Root folder | The folder in the collaboration branch where Data Factory stores its files. Use `/` for the repository root or a path such as `/adf` for a subfolder. |

Reference: [Microsoft Learn — Source control in Azure Data Factory](https://learn.microsoft.com/en-us/azure/data-factory/source-control).

## Azure Data Factory components

| Component | What it does |
| --- | --- |
| Pipeline | Groups activities into a workflow. For example, one pipeline can copy a file into a database and then run a validation step. |
| Activity | Performs one step in a pipeline, such as copying data from a file into a database table. |
| Dataset | Points to data an activity reads or writes, such as a file, folder, or database table. It describes the data rather than storing it. |
| Linked service | Defines how Data Factory connects to a data store or compute service. A dataset uses it to reach its data. |
| Mapping data flow | Defines transformations visually, such as filtering rows or deriving columns. A pipeline can run it as an activity. |
| Integration runtime | Provides the compute and network connectivity for operations such as copying data, running mapping data flows, or dispatching work to external compute. |

**Example:** A Copy activity moves a CSV file into a SQL table. The source and sink datasets point to the file and table, their linked services provide the connection details, and the integration runtime executes the copy. The pipeline can also run a mapping data flow when the data needs transformations beyond the copy.

References: [Pipelines and activities](https://learn.microsoft.com/en-us/azure/data-factory/concepts-pipelines-activities), [datasets and linked services](https://learn.microsoft.com/en-us/azure/data-factory/concepts-datasets-linked-services), [mapping data flows](https://learn.microsoft.com/en-us/azure/data-factory/concepts-data-flow-overview), and [integration runtime](https://learn.microsoft.com/en-us/azure/data-factory/concepts-integration-runtime).

[Original Confluence draft (includes the embedded images)](https://satishryali252.atlassian.net/wiki/spaces/~71202019bb7447d27d4ee3a5b8ea654a27b4e8/pages/edit-v2/1835009)

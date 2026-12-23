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

[Original Confluence draft (includes the embedded images)](https://satishryali252.atlassian.net/wiki/spaces/~71202019bb7447d27d4ee3a5b8ea654a27b4e8/pages/edit-v2/1835009)

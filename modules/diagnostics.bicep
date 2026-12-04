
param workspaceName string
param logAnalyticsId string

resource databricks 'Microsoft.Databricks/workspaces@2024-05-01' existing = {
  name: workspaceName
}

resource diagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'databricks-diagnostics'
  scope: databricks
  properties: {
    workspaceId: logAnalyticsId
    logs: [
      {
        categoryGroup: 'allLogs'
        enabled: true
      }
    ]
  }
}

output diagnosticSettingsId string = diagnostics.id

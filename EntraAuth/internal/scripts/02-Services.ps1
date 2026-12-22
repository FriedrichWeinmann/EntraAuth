# Registers the default service configurations
$endpointCfg = @{
	Name          = 'Endpoint'
	ServiceUrl    = 'https://api.securitycenter.microsoft.com/api'
	Resource      = 'https://api.securitycenter.microsoft.com'
	DefaultScopes = @()
	Header        = @{ 'Content-Type' = 'application/json' }
	HelpUrl       = 'https://learn.microsoft.com/en-us/microsoft-365/security/defender-endpoint/api/apis-intro?view=o365-worldwide'
}
Register-EntraService @endpointCfg

$securityCfg = @{
	Name          = 'Security'
	ServiceUrl    = 'https://api.security.microsoft.com/api'
	Resource      = 'https://security.microsoft.com/mtp/'
	DefaultScopes = @('AdvancedHunting.Read')
	Header        = @{ 'Content-Type' = 'application/json' }
	HelpUrl       = 'https://learn.microsoft.com/en-us/microsoft-365/security/defender/api-create-app-web?view=o365-worldwide'
}
Register-EntraService @securityCfg

$graphCfg = @{
	Name          = 'Graph'
	ServiceUrl    = @{
		Default      = 'https://graph.microsoft.com/v1.0'
		Global       = 'https://graph.microsoft.com/v1.0'
		China        = 'https://microsoftgraph.chinacloudapi.cn/v1.0'
		USGovGCC     = 'https://graph.microsoft.com/v1.0'
		USGovGCCHigh = 'https://graph.microsoft.us/v1.0'
		USGovDOD     = 'https://dod-graph.microsoft.us/v1.0'
	}
	Resource      = @{
		Default      = 'https://graph.microsoft.com'
		Global       = 'https://graph.microsoft.com'
		China        = 'https://microsoftgraph.chinacloudapi.cn'
		USGovGCC     = 'https://graph.microsoft.com'
		USGovGCCHigh = 'https://graph.microsoft.us'
		USGovDOD     = 'https://dod-graph.microsoft.us'
	}
	DefaultScopes = @()
	HelpUrl       = 'https://developer.microsoft.com/en-us/graph/quick-start'
}
Register-EntraService @graphCfg

$graphBetaCfg = @{
	Name          = 'GraphBeta'
	ServiceUrl    = @{
		Default      = 'https://graph.microsoft.com/beta'
		Global       = 'https://graph.microsoft.com/beta'
		China        = 'https://microsoftgraph.chinacloudapi.cn/beta'
		USGovGCC     = 'https://graph.microsoft.com/beta'
		USGovGCCHigh = 'https://graph.microsoft.us/beta'
		USGovDOD     = 'https://dod-graph.microsoft.us/beta'
	}
	Resource      = @{
		Default      = 'https://graph.microsoft.com'
		Global       = 'https://graph.microsoft.com'
		China        = 'https://microsoftgraph.chinacloudapi.cn'
		USGovGCC     = 'https://graph.microsoft.com'
		USGovGCCHigh = 'https://graph.microsoft.us'
		USGovDOD     = 'https://dod-graph.microsoft.us'
	}
	DefaultScopes = @()
	HelpUrl       = 'https://developer.microsoft.com/en-us/graph/quick-start'
}
Register-EntraService @graphBetaCfg

$azureCfg = @{
	Name          = 'Azure'
	ServiceUrl    = @{
		Default      = 'https://management.azure.com'
		Global       = 'https://management.azure.com'
		China        = 'https://management.chinacloudapi.cn'
		USGovGCC     = 'https://manage.usgovcloudapi.net'
		USGovGCCHigh = 'https://manage.usgovcloudapi.net'
		USGovDOD     = 'https://manage.usgovcloudapi.net'
	}
	Resource      = @{
		Default      = 'https://management.core.windows.net/'
		Global       = 'https://management.core.windows.net/'
		China        = 'https://management.core.chinacloudapi.cn/'
		USGovGCC     = 'https://management.core.windows.net/'
		USGovGCCHigh = 'https://management.core.usgovcloudapi.net/'
		USGovDOD     = 'https://management.core.usgovcloudapi.net/'
	}
	DefaultScopes = @()
	HelpUrl       = 'https://learn.microsoft.com/en-us/rest/api/azure/?view=rest-resources-2022-12-01'
	PagingProperty = 'nextLink'
}
Register-EntraService @azureCfg

$azureKeyVaultCfg = @{
	Name          = 'AzureKeyVault'
	ServiceUrl    = @{
		Default      = 'https://%VAULTNAME%.vault.azure.net'
		Global       = 'https://%VAULTNAME%.vault.azure.net'
		China        = 'https://%VAULTNAME%.vault.azure.cn'
		USGovGCC     = 'https://%VAULTNAME%.vault.azure.net'
		USGovGCCHigh = 'https://%VAULTNAME%.vault.usgovcloudapi.net'
		USGovDOD     = 'https://%VAULTNAME%.vault.usgovcloudapi.net'
	}
	Resource      = @{
		Default      = 'https://vault.azure.net'
		Global       = 'https://vault.azure.net'
		China        = 'https://vault.azure.cn'
		USGovGCC     = 'https://vault.azure.net'
		USGovGCCHigh = 'https://vault.usgovcloudapi.net'
		USGovDOD     = 'https://vault.usgovcloudapi.net'
	}
	DefaultScopes = @()
	HelpUrl       = 'https://learn.microsoft.com/en-us/rest/api/keyvault/?view=rest-keyvault-secrets-7.4'
	Parameters    = @{
		VaultName = 'Name of the Key Vault to execute against'
	}
	Query         = @{
		'api-version' = '7.4'
	}
	PagingProperty = 'nextLink'
}
Register-EntraService @azureKeyVaultCfg

$logAnalyticsCfg = @{
	Name          = 'LogAnalytics'
	ServiceUrl    = @{
		Default      = 'https://api.loganalytics.azure.com'
		Global       = 'https://api.loganalytics.azure.com'
		China        = 'https://api.loganalytics.azure.cn'
		USGovGCC     = 'https://api.loganalytics.azure.com'
		USGovGCCHigh = 'https://api.loganalytics.us'
		USGovDOD     = 'https://api.loganalytics.us'
	}
	Resource      = @{
		Default      = 'https://api.loganalytics.io'
		Global       = 'https://api.loganalytics.io'
		China        = 'https://api.loganalytics.azure.cn'
		USGovGCC     = 'https://api.loganalytics.io'
		USGovGCCHigh = 'https://api.loganalytics.us'
		USGovDOD     = 'https://api.loganalytics.us'
	}
	DefaultScopes = @()
	HelpUrl       = 'https://docs.microsoft.com/en-us/azure/azure-monitor/logs/api/overview'
	Header        = @{
		'Content-Type' = 'application/json'
	}
}
Register-EntraService @logAnalyticsCfg
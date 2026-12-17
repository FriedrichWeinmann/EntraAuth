function Register-EntraService {
	<#
	.SYNOPSIS
		Define a new Entra ID Service to connect to.
	
	.DESCRIPTION
		Define a new Entra ID Service to connect to.
		This allows defining new endpoints to connect to ... or overriding existing endpoints to a different configuration.
	
	.PARAMETER Name
		Name of the Service.
	
	.PARAMETER ServiceUrl
		The base Url requests will use.
		Provide either a string or a hashtable:
		- The string will be considered a plain url, used in all environments
		- A hashtable allows mapping different urls, one per environment

		Supported Environments:
		Default, Global, USGovGCC, USGovGCCHigh, USGovDOD, China

		The first in this list to be filled will be used as default value for those not specified,
		unless you also specify the environment to use with the "-Environment" parameter, in which case that one takes precedence.
	
	.PARAMETER Resource
		The Resource ID. Used when connecting to identify which scopes of an App Registration to use.
		Provide either a string or a hashtable:
		- The string will be considered a plain resource ID, used in all environments
		- A hashtable allows mapping different resource IDs, one per environment

		Supported Environments:
		Default, Global, USGovGCC, USGovGCCHigh, USGovDOD, China

		The first in this list to be filled will be used as default value for those not specified,
		unless you also specify the environment to use with the "-Environment" parameter, in which case that one takes precedence.
	
	.PARAMETER DefaultScopes
		Default scopes to request.
		Used in interactive delegate flows to provide a good default user experience.
		Default scopes should usually include common read scenarios.

	.PARAMETER Header
		Header data to include in each request.
	
	.PARAMETER HelpUrl
		Link for more information about this service.
		Ideally to documentation that helps setting up the connection.

	.PARAMETER NoRefresh
		Delegate authentication flows should not request refresh tokens.
		By default, delegate authentication flows will automatically request offline_access to get a refresh token.
		This refresh token allows requesting new tokens when the current one is expiring without requiring additional
		interactive logon actions.
		However, not all services support this scope.

	.PARAMETER Parameters
		Extra parameters a request will require.
		It expects a hashtable with the key being the parameter name, and the value being a description of that parameter.
		The ServiceUrl must include a placeholder for each parameter to insert into it.

		Example:
		Parameter: @{ VaultName = 'Name of the Key Vault to execute against' }
		ServiceUrl: https://%VAULTNAME%.vault.azure.net

	.PARAMETER Query
		Extra Query Parameters to automatically include on all requests.

	.PARAMETER RawOnly
		Disable default API response handling.
		By default, when executing a request via Invoke-EntraRequest, the response is processed as if it were a default Graph API standard response.
		Many other MS APIs follow the same standard, but not all do so.
		When enabling this setting on a service, all requests against that service will NOT have that processing applied and instead return raw responses.

	.PARAMETER Environment
		What environment this service should connect to.
		Defaults to: 'Global'

	.PARAMETER AuthenticationUrl
		The url used for the authentication requests to retrieve tokens.
		Usually determined by the "Environment" parameter, but may be overridden in case of need.

		Provide either a string or a hashtable:
		- The string will be considered a plain authentication URL, used on connects by default
		- A hashtable allows mapping different authentication URLs, one per environment

		Supported Environments:
		Default, Global, USGovGCC, USGovGCCHigh, USGovDOD, China

		Unless overridden, each environment is going to use the default environment used by Entra.
		When providing the "-Environment" parameter, the selected authentication url becomes the default-one when connecting through this service.

	.PARAMETER PagingProperty
		The name of the property on the web request response that contains the link to the next page of data.
		Used for paging purposes.
		Defaults to: '@odata.nextLink'

	.PARAMETER ValueProperty
		The name of the property containing the values in a multi-value response.
		Used to automatically expand those values from the response, rather than returning the wrapper.
		Is ignored when using the -Raw parameter.
		Defaults to: value
	
	.EXAMPLE
		PS C:\> Register-EntraService -Name Endpoint -ServiceUrl 'https://api.securitycenter.microsoft.com/api' -Resource 'https://api.securitycenter.microsoft.com'

		Registers the defender for endpoint API as a service.

    .EXAMPLE
        PS C:\> Register-EntraService -Name 'PowerBI' -ServiceUrl 'https://api.powerbi.com/v1.0/myorg' -Resource 'https://analysis.windows.net/powerbi/api' -DefaultScopes @('Dataset.Read.All', 'Report.Read.All') -Header @{ 'Accept' = 'application/json' }

        Registers Power BI REST API service with common read scopes and required headers.

    .EXAMPLE
        PS C:\> Register-EntraService -Name 'SharePointOnline' -ServiceUrl 'https://%TENANT%.sharepoint.com/_api' -Resource 'https://%TENANT%.sharepoint.com' -Parameters @{ Tenant = 'SharePoint tenant name (e.g., contoso)' } -DefaultScopes @('Sites.Read.All') -Query @{ '$format' = 'json' }

        Registers SharePoint Online REST API with dynamic tenant URL, requiring a tenant parameter and automatically formatting responses as JSON.

    .EXAMPLE
        PS C:\> Register-EntraService -Name 'CustomCRM' -ServiceUrl 'https://crm.contoso.com/api/v2' -Resource 'api://contoso-crm-app' -NoRefresh -RawOnly -Header @{ 'X-API-Version' = '2.0'; 'Accept' = 'application/json' }

        Registers a custom CRM API that doesn't support refresh tokens and requires raw response handling with custom API versioning headers.

	#>
	[CmdletBinding()]
	param (
		[Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true)]
		[string]
		$Name,

		[Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true)]
		$ServiceUrl,

		[Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true)]
		$Resource,

		[Parameter(ValueFromPipelineByPropertyName = $true)]
		[AllowEmptyCollection()]
		[string[]]
		$DefaultScopes = @(),

		[Parameter(ValueFromPipelineByPropertyName = $true)]
		[hashtable]
		$Header = @{},

		[Parameter(ValueFromPipelineByPropertyName = $true)]
		[string]
		$HelpUrl,

		[Parameter(ValueFromPipelineByPropertyName = $true)]
		[switch]
		$NoRefresh,

		[Parameter(ValueFromPipelineByPropertyName = $true)]
		[hashtable]
		$Parameters = @{},

		[Parameter(ValueFromPipelineByPropertyName = $true)]
		[Hashtable]
		$Query = @{},

		[Parameter(ValueFromPipelineByPropertyName = $true)]
		[switch]
		$RawOnly,

		[Environment]
		$Environment,

		[Parameter(ValueFromPipelineByPropertyName = $true)]
		$AuthenticationUrl,
		
		[Parameter(ValueFromPipelineByPropertyName = $true)]
		[string]
		$PagingProperty = '@odata.nextLink',
		
		[Parameter(ValueFromPipelineByPropertyName = $true)]
		[string]
		$ValueProperty = 'value'
	)
	begin {
		$environmentNames = @(
			'Default'
			'Global'
			'USGovGCC'
			'USGovGCCHigh'
			'USGovDOD'
			'China'
		)
	}
	process {
		$command = Get-Command Invoke-EntraRequest
		$badParameters = $Parameters.Keys | Where-Object { $_ -in $command.Parameters.Keys }
		if ($badParameters) {
			Invoke-TerminatingException -Cmdlet $PSCmdlet -Message "Cannot define parameters that collide with Invoke-EntraRequest: $($badParameters -join ', ')"
		}
		#region Authentication Url
		$authUrl = @{
			Default      = 'https://login.microsoftonline.com'
			Global       = 'https://login.microsoftonline.com'
			China        = 'https://login.chinacloudapi.cn'
			USGovGCC     = 'https://login.microsoftonline.us'
			USGovGCCHigh = 'https://login.microsoftonline.us'
			USGovDOD     = 'https://login.microsoftonline.us'
		}
		if ($PSBoundParameters.Keys -contains 'Environment') { $auhUrl.Default = $authUrl."$Environment" }
		if ($AuthenticationUrl) {
			if ($AuthenticationUrl -is [string]) { $authUrl.Default = $AuthenticationUrl.TrimEnd('/') }
			else {
				foreach ($envName in $environmentNames) {
					if ($AuthenticationUrl.$envName) { $authUrl.$envName = $AuthenticationUrl.$envName }
				}
			}
		}
		#endregion Authentication Url

		#region Resource
		$resourceHash = @{
			Default      = $null
			Global       = $null
			China        = $null
			USGovGCC     = $null
			USGovGCCHigh = $null
			USGovDOD     = $null
		}
		if ($Resource -is [string]) {
			foreach ($key in $($resourceHash.Keys)) {
				$resourceHash[$key] = $Resource
			}
		}
		else {
			$defaultResource = $null
			foreach ($envName in $environmentNames) {
				if ($Resource.$envName) {
					$defaultResource = $Resource.$envName
					break
				}
			}
			if ($PSBoundParameters.Keys -contains 'Environment') {
				if ($Resource."$Environment") {
					$defaultResource = $Resource."$Environment"
				}
			}
			if (-not $defaultResource) {
				Invoke-TerminatingException -Cmdlet $PSCmdlet -Message "Unable to resolve a resource from $Resource. Ensure it contains at least one of the following environments: $($environmentNames -join ', ')"
			}
			
			foreach ($key in $($resourceHash.Keys)) {
				if ($Resource.$key) { $resourceHash[$key] = $Resource.$key }
				else { $resourceHash[$key] = $defaultResource }
			}
		}
		#endregion Resource
		
		#region ServiceUrl
		$serviceHash = @{
			Default      = $null
			Global       = $null
			China        = $null
			USGovGCC     = $null
			USGovGCCHigh = $null
			USGovDOD     = $null
		}
		if ($ServiceUrl -is [string]) {
			foreach ($key in $($serviceHash.Keys)) {
				$serviceHash[$key] = $ServiceUrl
			}
		}
		else {
			$defaultService = $null
			foreach ($envName in $environmentNames) {
				if ($ServiceUrl.$envName) {
					$defaultService = $ServiceUrl.$envName
					break
				}
			}
			if ($PSBoundParameters.Keys -contains 'Environment') {
				if ($ServiceUrl."$Environment") {
					$defaultService = $ServiceUrl."$Environment"
				}
			}
			if (-not $defaultService) {
				Invoke-TerminatingException -Cmdlet $PSCmdlet -Message "Unable to resolve a service Url from $ServiceUrl. Ensure it contains at least one of the following environments: $($environmentNames -join ', ')"
			}
			
			foreach ($key in $($serviceHash.Keys)) {
				if ($ServiceUrl.$key) { $serviceHash[$key] = $ServiceUrl.$key }
				else { $serviceHash[$key] = $defaultService }
			}
		}
		#endregion ServiceUrl

		$script:_EntraEndpoints[$Name] = [PSCustomObject]@{
			PSTypeName        = 'EntraAuth.Service'
			Name              = $Name
			ServiceUrl        = $serviceHash
			Resource          = $resourceHash
			DefaultScopes     = $DefaultScopes
			Header            = $Header
			HelpUrl           = $HelpUrl
			NoRefresh         = $NoRefresh.ToBool()
			Parameters        = $Parameters
			Query             = $Query
			RawOnly           = $RawOnly.ToBool()
			AuthenticationUrl = $authUrl
			PagingProperty    = $PagingProperty
			ValueProperty     = $ValueProperty
		}
	}
}
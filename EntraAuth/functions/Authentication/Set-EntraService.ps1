function Set-EntraService {
	<#
	.SYNOPSIS
		Modify the settings on an existing Service configuration.
	
	.DESCRIPTION
		Modify the settings on an existing Service configuration.
		Service configurations are defined using Register-EntraService and define how connections and requests to a specific API service / endpoint are performed.
	
	.PARAMETER Name
		The name of the already existing Service configuration.
	
	.PARAMETER ServiceUrl
		The base Url requests will use.
	
	.PARAMETER Resource
		The Resource ID. Used when connecting to identify which scopes of an App Registration to use.
	
	.PARAMETER DefaultScopes
		Default scopes to request.
		Used in interactive delegate flows to provide a good default user experience.
		Default scopes should usually include common read scenarios.

	.PARAMETER Header
		Header data to include in each request.

	.PARAMETER Query
		Extra Query Parameters to automatically include on all requests.

	.PARAMETER Parameters
		Extra parameters a request will require.
		It expects a hashtable with the key being the parameter name, and the value being a description of that parameter.
		The ServiceUrl must include a placeholder for each parameter to insert into it.

		Example:
		Parameter: @{ VaultName = 'Name of the Key Vault to execute against' }
		ServiceUrl: https://%VAULTNAME%.vault.azure.net
	
	.PARAMETER HelpUrl
		Link for more information about this service.
		Ideally to documentation that helps setting up the connection.

	.PARAMETER NoRefresh
		Delegate authentication flows should not request refresh tokens.
		By default, delegate authentication flows will automatically request offline_access to get a refresh token.
		This refresh token allows requesting new tokens when the current one is expiring without requiring additional
		interactive logon actions.
		However, not all services support this scope.

	.PARAMETER RawOnly
		Disable default API response handling.
		By default, when executing a request via Invoke-EntraRequest, the response is processed as if it were a default Graph API standard response.
		Many other MS APIs follow the same standard, but not all do so.
		When enabling this setting on a service, all requests against that service will NOT have that processing applied and instead return raw responses.

	.PARAMETER PagingProperty
		The name of the property on the web request response that contains the link to the next page of data.
		Used for paging purposes.

	.PARAMETER ValueProperty
		The name of the property containing the values in a multi-value response.
		Used to automatically expand those values from the response, rather than returning the wrapper.
		Is ignored when using the -Raw parameter.
	
	.EXAMPLE
		PS C:\> Set-EntraService -Name Endpoint -ServiceUrl 'https://api-us.securitycenter.microsoft.com/api'

		Changes the service url for the "Endpoint" service to 'https://api-us.securitycenter.microsoft.com/api'.
		Note: It is generally recommened to select the service url most suitable for your tenant, geographically:
		https://learn.microsoft.com/en-us/microsoft-365/security/defender-endpoint/api/exposed-apis-list?view=o365-worldwide#versioning
	#>
	[Diagnostics.CodeAnalysis.SuppressMessageAttribute("PSUseShouldProcessForStateChangingFunctions", "")]
	[CmdletBinding()]
	param (
		[Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
		[ArgumentCompleter({ Get-ServiceCompletion $args })]
		[ValidateScript({ Assert-ServiceName -Name $_ })]
		[string]
		$Name,

		$ServiceUrl,

		$Resource,

		[AllowEmptyCollection()]
		[string[]]
		$DefaultScopes,

		[Hashtable]
		$Header,

		[hashtable]
		$Query,

		[hashtable]
		$Parameters,

		[string]
		$HelpUrl,

		[switch]
		$NoRefresh,

		[switch]
		$RawOnly,
		
		[string]
		$PagingProperty,
		
		[string]
		$ValueProperty
	)
	process {
		$environmentNames = 'Default', 'Global', 'USGovGCC', 'USGovGCCHigh', 'USGovDOD', 'China'

		$service = $script:_EntraEndpoints.$Name
		if ($PSBoundParameters.Keys -contains 'ServiceUrl') {
			if ($ServiceUrl -is [string]) {
				$service.ServiceUrl.Default = $ServiceUrl
				$service.ServiceUrl.Global = $ServiceUrl
			}
			else {
				foreach ($envName in $environmentNames) {
					if ($ServiceUrl.$envName) {
						$service.ServiceUrl.$envName = $ServiceUrl.$envName
					}
				}
			}
		}
		if ($PSBoundParameters.Keys -contains 'Resource') {
			if ($Resource -is [string]) {
				$service.Resource.Default = $Resource
				$service.Resource.Global = $Resource
			}
			else {
				foreach ($envName in $environmentNames) {
					if ($Resource.$envName) {
						$service.Resource.$envName = $Resource.$envName
					}
				}
			}
		}

		if ($PSBoundParameters.Keys -contains 'DefaultScopes') { $service.DefaultScopes = $DefaultScopes }
		if ($PSBoundParameters.Keys -contains 'Header') { $service.Header = $Header }
		if ($PSBoundParameters.Keys -contains 'Query') { $service.Query = $Query }
		if ($PSBoundParameters.Keys -contains 'Parameters') { $service.Parameters = $Parameters }
		if ($PSBoundParameters.Keys -contains 'HelpUrl') { $service.HelpUrl = $HelpUrl }
		if ($PSBoundParameters.Keys -contains 'NoRefresh') { $service.NoRefresh = $NoRefresh.ToBool() }
		if ($PSBoundParameters.Keys -contains 'RawOnly') { $service.RawOnly = $RawOnly.ToBool() }
		if ($PSBoundParameters.Keys -contains 'PagingProperty') { $service.PagingProperty = $PagingProperty }
		if ($PSBoundParameters.Keys -contains 'ValueProperty') { $service.ValueProperty = $ValueProperty }
	}
}
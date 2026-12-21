function Connect-ServiceIdentity {
	<#
	.SYNOPSIS
		Connect as the current Managed Identity.

	.DESCRIPTION
		Connect as the current Managed Identity.
		Only works from within the context of a managed environment, such as Azure Functions with enabled MSI.

	.PARAMETER Resource
		The resource to get a token for.

	.PARAMETER IdentityID
		ID of the User-Managed Identity to connect as.

	.PARAMETER IdentityType
		Type of the User-Managed Identity.

	.PARAMETER Cmdlet
		The $PSCmdlet of the calling command.
		If specified, errors are triggered in the caller's context.

	.EXAMPLE
		PS C:\> Connect-ServiceIdentity -Resource 'https://vault.azure.net'

		Connect as the current managed identity, retrieving a token for the Azure Key Vault.

	.LINK
		https://learn.microsoft.com/en-us/azure/app-service/overview-managed-identity
	#>
	[CmdletBinding()]
	param (
		[Parameter(Mandatory = $true)]
		[string]
		$Resource,

		[AllowEmptyString()]
		[AllowNull()]
		[string]
		$IdentityID,

		[AllowEmptyString()]
		[AllowNull()]
		[string]
		$IdentityType,

		$Cmdlet = $PSCmdlet
	)
	process {
		# Logic for Azure VMs
		try {
			$vmMetadata = $null
			$param = @{
				Headers = @{Metadata = 'true' }
				Method  = 'GET'
				Uri     = 'http://169.254.169.254/metadata/instance?api-version=2021-02-01'
			}
			if ($PSVersionTable.PSVersion.Major -ge 7) { $param.NoProxy = $true }
			$vmMetadata = Invoke-RestMethod @param
		}
		catch {
			$vmMetadata = $null
		}
		if ($vmMetadata.compute.azEnvironment -like '*Azure*') {
			Write-Verbose 'We are running on an Azure VM. Setting Environment Variables'
			$isAzureVM = $true
			$env:IDENTITY_ENDPOINT = 'http://169.254.169.254/metadata/identity/oauth2/token'
			$env:IDENTITY_API_VERSION = '2018-02-01'
		}

		if (
			-not $env:IDENTITY_ENDPOINT -or
			(
				-not $env:IDENTITY_HEADER -and
				-not $isAzureVM
			)
		) {
			Invoke-TerminatingException -Cmdlet $Cmdlet -Message 'Cannot identify a Managed Identity. MSI logon not possible!' -Category ConnectionError
		}

		$apiVersion = $env:IDENTITY_API_VERSION
		if (-not $apiVersion) { $apiVersion = '2019-08-01' }

		$url = "$($env:IDENTITY_ENDPOINT)?resource=$Resource&api-version=$apiVersion"
		if ($IdentityID) {
			$labels = @{
				ClientID    = 'client_id'
				ResourceID  = 'msi_res_id'
				PrincipalID = 'principal_id'
			}
			$url = $url + "&$($labels[$IdentityType])=$($IdentityID)"
		}

		try {
			Write-Verbose "$url"
			$param = @{
				Uri = $url
			}
			if ($isAzureVM) {
				$param.Headers = @{Metadata = 'true' }
			}
			else {
				$param.Headers = @{'X-IDENTITY-HEADER' = $env:IDENTITY_HEADER }
			}
			if ($PSVersionTable.PSVersion.Major -ge 7) { $param.NoProxy = $true }

			$authResponse = Invoke-RestMethod @param -ErrorAction Stop
		}
		catch {
			Invoke-TerminatingException -Cmdlet $Cmdlet -Message "Failed to connect via Managed Identity: $_" -ErrorRecord $_
		}

		Read-AuthResponse -AuthResponse $authResponse
	}
}
function Get-EntraThrottlingHandler {
	<#
	.SYNOPSIS
		Lists registered Throttling Handlers.
	
	.DESCRIPTION
		Lists registered Throttling Handlers.
		Throttling Handlers are plugins that allow EntraAuth to correctly handle throttling from an API.
		For more details, see docs on Register-EntraThrottlingHandler.
	
	.PARAMETER Name
		Name of the Throttling Handler to retrieve.
		Defaults to: *
	
	.EXAMPLE
		PS C:\> Get-EntraThrottlingHandler

		Lists all registered Throttling Handlers
	#>
	[CmdletBinding()]
	param (
		[string]
		$Name = '*'
	)
	process {
		$($script:_ThrottlingHandlers.Values) | Where-Object Name -like $Name
	}
}
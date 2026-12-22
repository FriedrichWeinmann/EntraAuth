function Unregister-EntraThrottlingHandler {
	<#
	.SYNOPSIS
		Removes / Unregisters a Throttling Handler.
	
	.DESCRIPTION
		Removes / Unregisters a Throttling Handler.
	
	.PARAMETER Name
	Parameter description
	
	.EXAMPLE
		PS C:\> Unregister-EntraThrottlingHandler -Name Security
		
		Removes / Unregisters the "Security" Throttling Handler.
	#>
	[CmdletBinding()]
	param (
		[Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = '*')]
		[string[]]
		$Name
	)
	process {
		foreach ($entry in $Name) {
			if (-not $script:_ThrottlingHandlers.ContainsKey($entry)) {
				Write-Verbose "Throttling Handler $entry not found"
				continue
			}
			$script:_ThrottlingHandlers.Remove($entry)
		}
	}
}
function Register-EntraThrottlingHandler {
	<#
	.SYNOPSIS
		Register a new Throttling Handler used during Invoke-EntraRequest.
	
	.DESCRIPTION
		Register a new throttling handler used during Invoke-EntraRequest.
		When requests fail during Invoke-EntraRequest, they may fail for many reasons, one of them being throttling.
		When that happens, we want to try again once the API is ready for our request.

		Different services may have different ways of reporting that fact, and the time to wait.

		A Throttling Handler allows you to provide custom code that detects this and reports the time in seconds for Invoke-EntraRequest to wait.

		The code provided receives the error information as a single hashtable:

		@{
			ErrorRecord = $_
			Uri         = $uri
		}

		If additional data is needed - specified through the "-NeedsDetails" parameter during registration - this will instead become:

		@{
			ErrorRecord    = $_
			Uri            = $uri
			Details        = $(try { $_.ErrorDetails.Message | ConvertFrom-Json } catch {})
			DetailsMessage = $_.ErrorDetails.Message
			Message        = "$_"
		}

		The scriptblock should not cause any errors ever.
		It should return an object with two properties: "Type" and "Seconds"
		- Type should always be the string "Wait". This is reserved for future feature use, in case other kinds of throttling behaviors need to be implemented.
		- Seconds should be the number of seconds to wait.

		If the Throttling Handler does not apply, return nothing.
	
	.PARAMETER Name
		Name of the Throttling handler.
		Each name must be unique, in case of name collision, the previous one will be overridden.
	
	.PARAMETER Description
		A description of the Throttling handler, purely for documentation purposes.
	
	.PARAMETER Priority
		The order in which Throttling Handlers are checked is based on their priority.
		Handlers with the lowest numbers are processed first and only the first applicable Handler is respected.
		Defaults to: 50
	
	.PARAMETER NeedsDetails
		Whether the Throttling Handler needs additional information.
		By default, the input hashtable only includes the ErrorRecord and request uri.
		If you require access to the processed json of the ErrorDetails, enable this to true.
	
	.PARAMETER Code
		The code that performs the throttling calculation.
	
	.EXAMPLE
		PS C:\> Register-EntraThrottlingHandler -Name Sharepoint -Description "Throttling handling for Sharepoint requests" -Priority 10 -Code $scriptblock

		Registers a Throttling Handler for the Sharepoint API.
	#>
	[CmdletBinding()]
	param (
		[Parameter(Mandatory = $true)]
		[string]
		$Name,

		[string]
		$Description,

		[int]
		$Priority = 50,

		[switch]
		$NeedsDetails,

		[Parameter(Mandatory = $true)]
		[scriptblock]
		$Code
	)
	process {
		$script:_ThrottlingHandlers[$Name] = [PSCustomObject]@{
			PSTypeName   = 'EntraAuth.ThrottlingHandler'
			Name         = $Name
			Description  = $Description
			Priority     = $Priority
			NeedsDetails = $NeedsDetails.ToBool()
			Code         = $Code
		}
	}
}
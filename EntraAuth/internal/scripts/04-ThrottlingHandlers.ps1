<#
> $Fail:

@{
	ErrorRecord = $_
	Details = $_.ErrorDetails.Message | ConvertFrom-Json
	DetailsMessage = $_.ErrorDetails.Message
	Message = "$_"
}
#>
$default = @{
	Name = 'Default'
	Description = 'Default throttling handler, following the main Graph API pattern'
	Priority = 1
	Code = {
		Param ($Fail)
		if ($Fail.ErrorRecord.Exception.Response.StatusCode -ne 429) { return }
		if ($PSVersionTable.PSVersion.Major -le 5) {
			if ($Fail.ErrorRecord.Exception.Response.Headers -notcontains 'Retry-After') { return }
			$seconds = $Fail.ErrorRecord.Exception.Response.GetResponseHeader("Retry-After") -as [int]
		}
		else {
			if ($Fail.ErrorRecord.Exception.Response.Headers.Key -notcontains 'Retry-After') { return }
			$seconds = $Fail.ErrorRecord.Exception.Response.Headers.RetryAfter.Delta.TotalSeconds -as [int]
		}

		if (-not $seconds) { return }
		
		[PSCustomObject]@{
			Type = 'Wait'
			Seconds = 1 + $seconds
		}
	}
}
Register-EntraThrottlingHandler @default
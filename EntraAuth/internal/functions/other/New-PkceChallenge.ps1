function New-PkceChallenge {
	<#
	.SYNOPSIS
		Calculates Challenge and Verifier for the Authorization Code flow's implementation of the PKCE RFC
		
	.DESCRIPTION
		Calculates Challenge and Verifier for the Authorization Code flow's implementation of the PKCE RFC (#7636)
		This is used to prevent another local client from intercepting the authentication redirect.

		Flow Docs: https://learn.microsoft.com/en-us/entra/identity-platform/v2-oauth2-auth-code-flow
		IETF RFC: https://www.rfc-editor.org/info/rfc7636/

	.PARAMETER CodeVerifier
		The verifier text to use.
		Optional, will automatically generate a valid verifier if not specified.

		Must only contain alphanumeric characters, ".", "~", "-", or "_".
		Must be no shorter than 43 and no longer than 128 characters in total.
	
	.PARAMETER Length
		The length of the verifier to generate, if not providing one.
		Only used when NOT specifying the -CodeVerifier parameter.
		Defaults to: 128
	
	.EXAMPLE
		PS C:\> New-PkceChallenge

		Generates a new PKCE Challenge/Verifier set for use in the Authorization Code flow.

	.NOTES
		Original Author: Ben Reader
		Editor / Refactor: Friedrich Weinmann
		Contribution Url: https://github.com/FriedrichWeinmann/EntraAuth/issues/6
	#>
	[Diagnostics.CodeAnalysis.SuppressMessageAttribute("PSUseShouldProcessForStateChangingFunctions", "")]
	[CmdletBinding()]
	param(
		[ValidateScript({
				if ($_ -notmatch '^[a-zA-Z0-9-._~]+$') { throw 'Code Verifier can only contain alphanumeric characters and . ~ - _' }
				if ($_.Length -gt 128 -or $_.Length -lt 43) { throw 'Code Verifier length must be of 43 to 128 characters in length (inclusive).' }
				$true
			})]
		[string]
		$CodeVerifier,
        
		[ValidateRange(43, 128)]
		[int]
		$Length = 128
	)

	if (-not $CodeVerifier) {
		<#
		Char 48-58: 0-9
		Char 65-90: A-Z
		Char 97-122: a-z
		#>
		$CodeVerifier = -join (((48..57) * 4) + ((65..90) * 4) + ((97..122) * 4) | Get-Random -Count $length | ForEach-Object { [char]$_ })
	}
        
	$hashAlgo = [System.Security.Cryptography.HashAlgorithm]::Create('sha256')
	$hash = $hashAlgo.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($CodeVerifier))
	$b64Hash = [System.Convert]::ToBase64String($hash)
	$code_challenge = $b64Hash.Substring(0, 43)

	$code_challenge = $code_challenge.Replace('/', '_')
	$code_challenge = $code_challenge.Replace('+', '-')
	$code_challenge = $code_challenge.Replace('=', '')

	[pscustomobject]@{
		Verifier  = $CodeVerifier
		Challenge = $code_challenge
	}
}
<#
$pkce = New-PKCE

$pkce.code_challenge # use this in your authorizationUrl
$pkce.code_verifier # use this in your token request param
#>
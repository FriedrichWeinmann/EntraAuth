# Changelog

## 2.1.103 (2026-12-22)

+ New: Get-EntraThrottlingHandler - Lists registered Throttling Handlers.
+ New: Register-EntraThrottlingHandler - Register a new Throttling Handler used when requests fail, to see whether the failure was due to throttling, and if so, how long one should wait before trying again.
+ New: Unregister-EntraThrottlingHandler - Removes / unregisters a registered Throttling Handler
+ Upd: Service Azure - added override for paging property, enabling correct paging handling out-of-the-box
+ Upd: Service AzureKeyVault - added override for paging property, enabling correct paging handling out-of-the-box
+ Fix: Federated Credentials - fails on Windows PowerShell 5.1
+ Fix: Connect-EntraService - when using `-UseRefreshToken` with multiple services, it will only process the first service specified.
+ Fix: Authorization Code - Rare edgecase could lead to infinite hang.
+ Fix: Invoke-EntraRequest - Fails to build propery query if provided Url already contains queries.
+ Fix: Identity - Fails on PS7 with proxy enabled
+ Fix: Register-EntraService - fails to properly apply the `-Environment` parameter
+ Fix: Import-EntraToken - fails to import a token originally of type 'Identity'
+ Fix: Connect-EntraService - with `-FallbackAzAccount` set and multiple services specified, it will try to connect to each service n times, where n is the number of services specified.
+ Fix: New-EntraFilterBuilder - now properly escapes quotes in values (if needed)

## 2.0.89 (2026-12-17)

+ Upd: Service Graph - Added environment-specific service urls and resource IDs
+ Upd: Service GraphBeta - Added environment-specific service urls and resource IDs
+ Upd: Service Azure - Added environment-specific service urls and resource IDs
+ Upd: Service AzureKeyVault - Added environment-specific service urls and resource IDs
+ Upd: Service LogAnalytics - Added environment-specific service urls and resource IDs
+ Upd: Connect-EntraService - when using `-UseRefreshToken` with multiple services, it will now only prompt once and reuse the refresh token from that for subsequent authentication calls
+ Upd: Authorization Code - Implemented PKCE Challenge/Verifier (IETF RFC 7636). Thank you @tabs-not-spaces for the contribution (#6)
+ Upd: Invoke-EntraRequest - added `-PagingProperty` to allow customizing which property includes the link to the next dataset.
+ Upd: Invoke-EntraRequest - added `-ValueProperty` to allow customizing which property is assumed to contain the values on a multi-value response.
+ Upd: Invoke-EntraRequest - updated `-Service` to allow passing EntraToken objects as Service
+ Upd: Assert-EntraConnection - updated `-Service` to allow passing EntraToken objects as Service
+ Upd: Register-EntraService - Updated `-AuthenticationUrl` to allow providing environment-specific urls
+ Upd: Register-EntraService - Updated `-Resource` to allow providing environment-specific resource IDs
+ Upd: Register-EntraService - Updated `-ServiceUrl` to allow providing environment-specific urls
+ Upd: Register-EntraService - Added `-PagingProperty` parameter to allow specifying what property on request responses contains the link to the next data page.
+ Upd: Register-EntraService - Added `-ValueProperty` parameter to allow specifying what property on request responses contains the values, when returning a list of values.
+ Upd: Set-EntraService - Updated `-Resource` to allow providing environment-specific resource IDs
+ Upd: Set-EntraService - Updated `-ServiceUrl` to allow providing environment-specific urls
+ Upd: Set-EntraService - Added `-PagingProperty` parameter to allow specifying what property on request responses contains the link to the next data page.
+ Upd: Set-EntraService - Added `-ValueProperty` parameter to allow specifying what property on request responses contains the values, when returning a list of values.
+ Upd: Set-EntraService - Added `-RawOnly` parameter to allow forcing all requests into raw mode.
+ Upd: Set-EntraService - Added `-Parameter` parameter to allow specifying extra parameters required on requests.
+ Upd: Set-EntraService - Added `-Query` parameter to allow specifying extra query parameters passed on each request.
+ Fix: Identity - Fails on an Azure-Managed VM with an Identity.
+ Fix: FederatedCredential - FederatedParameters are not honored on token refresh, impacting Federation Providers that require them (e.g. Using MSI with a User-Assigned identity)
+ Fix: Connect-EntraService - `-FallBackAzAccount` leads to followup issues when needed, due to incorrect processing loop termination.
+ Fix: Connect-EntraService - Fails to request correct scopes in Delegate flows against custom APIs. Scopes consented through the portal are unaffected.
+ Fix: Invoke-EntraRequest - Dynamic parameters for service for service of explicitly bound token do not show
+ Fix: Set-EntraService - `-NoRefresh` breaks HelpUri, but does not update its own setting
+ Fix: Authorization Code - Rick&Roll works again
+ Fix: Authorization Code - Infinite wait if tab is closed faster than the redirect to "Authentication completed" can handle

## 1.8.58 (2026-11-10)

+ Upd: Connect-EntraService - added `-FederatedParameters` parameter to pass parameters to federation providers
+ Upd: Federation Provider EntraMSI - added support for User-Defined Managed Identities. Provide Federated Parameters: IdentityID and IdentityType.

## 1.8.56 (2026-09-24)

+ Fix: Invoke-EntraRequest - fails json conversion if on error the API does not return json error message details

## 1.8.55 (2026-06-08)

+ Fix: Service: Azure Log Analytics not registered correctly.

## 1.8.54 (2026-06-06)

+ New: Service for connecting to the Log Analytics Api
+ Upd: Invoke-EntraRequest - added integrated support for delta request

## 1.8.52 (2026-02-20)

+ Fix: Connect-EntraService - Federated Credentials fail to refresh the token correctly
+ Fix: Filter Builder - custom filter conditions might not be evaluated correctly, if they contain multiple clauses.

## 1.8.50 (2025-07-21)

+ Fix: Federation Provider EntraMSI - unable to resolve Federation Provider

## 1.8.49 (2025-07-21)

+ New: Federation Provider EntraMSI - added a default federation provider for Managed Identities in Entra.
+ Upd: Invoke-EntraRequest - added parameter `-ContentType`
+ Upd: Connect-EntraService - now supports custom RedirectUris for AuthorizationCode flow

## 1.8.46 (2025-07-11)

+ New: Register-EntraFederationProvider - Register logic to automatically retrieve the assertion needed in a Federated Credential authentication flow.
+ New: Get-EntraFederationProvider - Lists all registered Federation Providers.
+ New: Resolve-EntraFederationProvider - Resolves which Federation Provider to use to calculate the Federation Credentials to use.
+ Upd: Connect-EntraService - now supports Federated Credentials flow
+ Upd: Connect-EntraService - AuthorizationCode flows no longer redirects to github at the end
+ Upd: Documentation update to provide better examples to many commands (#42; Many thanks, @Mynster9361)
+ Fix: Connect-EntraService - DeviceCode flow did not require TenantID when it is actually necessary

## 1.7.39 (2025-04-15)

+ Upd: New-EntraFilterBuilder - Now supports both AND and OR logic.
+ Upd: New-EntraFilterBuilder - Now supports adding other filter builders as nested filter.
+ Upd: New-EntraFilterBuilder - Now allows specifying, whether values should be put in quotes.
+ Fix: New-EntraFilterBuilder - does not respect order of conditions for custom filters.

## 1.7.35 (2025-03-25)

+ New: New-EntraFilterBuilder - Creates a new OData-Filter construction helper.
+ New: New-EntraServiceSelector - Creates a helper type designed to help make a module implementing EntraAuth more flexible about what EntraAUth service to use.

## 1.6.33 (2025-03-10)

+ New: New-EntraCustomToken - Create a custom token compatible with EntraAuth.
+ Upd: Register-EntraService - add `RawOnly` parameter to have all requests to that service use raw processing by default.

## 1.5.31 (2025-03-05)

+ Upd: Invoke-EntraRequest - now allows overriding default header entries

## 1.5.30 (2025-03-05)

+ Upd: Connect-EntraService - now accepts "Graph" or "Azure" as ClientID, resolving the respective first party App IDs.
+ Fix: Connect-EntraService - fails to find a certificate by name, when the cert store contains only a single certificate

## 1.5.28 (2025-02-14)

+ New: Import-EntraToken - Imports a token into the local token store.
+ Upd: Connect-EntraService - added `-FallbackAzAccount` parameter to allow MSI authentication to fall back to the existing Az Session in case of trouble.
+ Upd: Connect-EntraService - enabled multiple secret names to be specified when logging in via Key Vault.
+ Upd: Token - default Query values are now copied onto the token from the service configuration.
+ Upd: Invoke-EntraRequest - uses default Query values from the token, rather than the service configuration

## 1.4.23 (2025-01-14)

+ Upd: Connect-EntraService - removed TenantID requirement for most delegate flows, defaulting the parameter to "organizations". TenantID on the managed token object is now read from the returned token.

## 1.4.22 (2024-12-04)

+ Upd: Connect-EntraService - added `-UseRefreshToken` parameter for delegate flows, showing the interactive prompts only if needed.

## 1.4.21 (2024-11-26)

+ Upd: Added support for authenticating using an existing refresh token
+ Fix: Invoke-EntraRequest - "body not supported with this method" error when using Get requests with a body (#23)

## 1.3.19 (2024-10-13)

+ Upd: Invoke-EntraRequest - `-Body` parameter now supports raw string or custom objects.

## 1.3.18 (2024-10-08)

+ Upd: Added support for authenticating using the current Az.Accounts session
+ Upd: Added support for Sovereign Clouds (USGov, USGovDOD, China) and custom authentication urls.
+ Fix: Certificate Logon fails on timezones after UTC

## 1.2.15 (2024-07-31)

+ Fix: Refresh token may fail to authenticate to correct application
+ Fix: Managed Identity authentication fails on Azure VMs

## 1.2.13 (2024-05-22)

+ New: Supporting Managed Identity (User-Assigned or System Managed)
+ Upd: Service Configuration - can specify default query parameters.

## 1.1.11 (2024-05-21)

+ New: Service configurations - Added configurations for Azure & AzureKeyVault.
+ Upd: Connect-EntraService - Added support for direct Key Vault integration.
+ Upd: Service configurations - Added capability to require additional parameters that modify the base Service Url.
+ Fix: Token Renewal - bad parameter ServiceUrl.
+ Fix: Asset-EntraConnection - bad error message when assertion fails.

## 1.0.6 (2024-05-15)

+ Upd: Invoke-EntraRequest - added -NoPaging parameter to support disabling paging.
+ Upd: Invoke-EntraRequest - added -Raw parameter to support returning unprocessed results.

## 1.0.4 (2024-04-19)

+ Fix: Connect-EntraService - fails to register new sessions (#10)

## 1.0.3 (2024-03-24)

+ Upd: Connect-EntraService - added -Resource parameter to allow creating tokens without requiring a service (#7)
+ Upd: Connect-EntraService - added -BrowserMode parameter to allow pasting the link to whatever browser you prefer (#3)
+ Fix: Connect Browser - unknown command when PSFramework is not installed

## 1.0.0 (2024-03-20)

+ Initial Release

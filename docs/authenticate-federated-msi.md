# Application: Federated Credentials - With an Entra Managed Identity

> [Back to Overview](overview.md)

## What is This?

Generally, when using an Application, you need to provide evidence, that you are who you claim to be and are authorized to use it.
In [Application mode](application-vs-delegate.md), this usually means either a [Client Secret](authenticate-clientsecret.md) or [Certificate](authenticate-certificate.md).

A Managed Identity - such as an Automation Account Runbook, an Azure Function App, or an Azure-Managed VM - [can authenticate as itself](authenticate-identity.md).
But that means you do not have an Application, which makes it harder to assign scopes.

Federated Credentials allow you to combine the two methods:
With your Managed Identity you retrieve a token at runtime that counts as secret for the application.

This has two major advantages over [Client Secret](authenticate-clientsecret.md) or [Certificate](authenticate-certificate.md) based authentication:

+ Will never expire
+ Cannot be stolen

Generally, Federated Credentials should be chosen over their two alternatives whenever possible.

> Other Scenarios

Federated Credentials can be used to allow identities from other Systems or Services access.
This is not covered by this guide, but for example, it is possivle to [Use Federated Credentials from within a Github Action](authenticate-federated-github.md).

## Configure

> Enabling Identity

In case you need to enable the Identity on the resource first, look in the [Azure Portal](https://portal.azure.com) for the resource (Virtual Machine, Function App, ...).
In its portal page, this setting can usually be found under `Security > Identity`:

![Enable Identity](pictures/06-01-EnableIdentity.png)

Toggle it on if not yet enabled.

That's it.

> Configure Federated Credentials

In the application's portal page, switch to `Certificates & Secrets`, select the `Federated Credentials` tab and finally `Add credential`.

![Add a Federated Credential](pictures/07-01-AddCredential.png)

On the next page, select the `Managed Identity` scenario.

![Select Scenario "Managed Identity"](pictures/07-02-SelectMSI.png)

Then all that remains is to select the managed identity (make sure you select the correct subscription before searching in the search dialogue that pops up) and to pick an arbitrary name.
Feel free to add a description as well, though that is optional.

![Select Identity and Name](pictures/07-03-SelectIdentityAndName.png)

And with the blue Add button at the bottom the credential is configured:

![Federated Credential has been created and shows in the table](pictures/07-04-AllIsWell.png)

## Authentication & Executing Queries

> This example assumes that you have granted the "Group.Read.All" Graph API permission to the application.

```powershell
$clientID = '63a71861-498b-46ae-0000-6b5c142010e1'
$tenantID = 'a948c2b3-8eb2-498a-0000-c32aeeaa0f90'

# Connect using the managed identity as secret
Connect-EntraService -ClientID $clientID -TenantID $tenantID -Federated
```

Once connected, we are now ready to use the connection to query all groups in our tenant:

```powershell
Invoke-EntraRequest -Path groups
```

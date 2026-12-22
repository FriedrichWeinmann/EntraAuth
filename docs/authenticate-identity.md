# Application: Identity

> [Back to Overview](overview.md)

## What is this?

Previously articles - for example [Authenticating using a Certificate](authenticate-certificate.md) - assumed you had a secret on hand to proof your right to use a specific application.
There are basically two kinds of _Service Accounts_ in Entra for our purposes:

+ Enterprise Applications
+ Managed Identities

These are collectively known as "Service Principals".

> There are more types, but they do not really matter from an automation perspective.

Enterprise Applications map to an App Registration and are what we used so far.
Authenticating to them requires a secret, such as a certificate.

_Managed Identities_ however are identities Azure _knows_ who they are (because they run securely on Azure and are managed by Azure).
With that, we can skip any secrets to prove who we are - Entra already knows.

Examples:

+ Azure Function Apps (with enabled Identity, a config setting in its Portal page)
+ Automation Account Runbooks (Identity already enabled by default)
+ Azure VMs (with enabled Identity, a config setting in its Portal page)

## Configure

> Enabling Identity

In case you need to enable the Identity on the resource first, look in the [Azure Portal](https://portal.azure.com) for the resource (Virtual Machine, Function App, ...).
In its portal page, this setting can usually be found under `Security > Identity`:

![Enable Identity](pictures/06-01-EnableIdentity.png)

Toggle it on if not yet enabled.

That's it.

> Granting Rights

Just because your code can log in under an Identity, this does not mean you have any particular permissions to do something.
There is no portal page where you can request scopes and have some admin grant consent, as was the case before.

Now?

Well, there are two things we can do:

+ Access Resources that need no scopes. Anything in the Azure Resource Manager space (starting/stopping a VM, accessing a Key Vault, etc.) do not need one. Yes, you can store the certificate to an App Registration in a Key Vault, then access that through Identity auth, and then pivot to using the certificate.
+ Grant Scopes to a Managed Identity

You can directly grant scopes to a Managed Identity, but not through the portal.
With the Graph Api, this can be done, however it can be a bit of a chore.
Especially organizationally.

Either way, if you want to do that, [here is a tool for it with examples in the readme](https://github.com/FriedrichWeinmann/EntraAuth.Graph.Application).

For resource access in the ARM space, things are easier:

Under `Access Control (IAM)`: Select `Add > New Role Assignment`

![Start Adding a new Role Assignment](pictures/06-02-AccessControl-Start.png)

Then select the role you want.
Generally, we want to assign least privilege needed, so this may need some research.
There are extremely specific roles, or the general admin roles.
While it sounds plain, "Contributor" is actually a really pwoerful right and generally enough for all you might need to do.

![Select a Role](pictures/06-03-SelectRole.png)

Then move to `Next` at the bottom and start selecting a member.
First select `Managed Identity`, then `Select Members`

![Select Managed Identity, then Select members](pictures/06-04-Member1.png)

Then make sure that on the right side you have selected the correct subscription and identity type:

![Select Subscription and Identity Type](pictures/06-05-Member2.png)

Select your chosen Identity and hit "Select":

![Pick Identity and hit Select](pictures/06-06-Member3.png)

Then move to `Review and Assign` and confirm the final verification.

## Authentication & Executing Queries

The Authentication is simple:

```powershell
Connect-EntraService -Service AzureKeyVault -Identity
```

No further information needed, this is it.

Now let's use it:

```powershell
Invoke-EntraRequest -Service AzureKeyVault -Path "secrets/MySecret/versions" -VaultName MyVault
```

## Limits

The main issue with Identity authentication:
Most organizations handle scopes needed through App Registrations:

+ Admin Creates App Registration and Adds scopes they need
+ Admin creates ticket to have scopes approved
+ Central App Management team reviews ticketrs and approves

This does not work with Managed Identities, unless ... unless you use [Federated Credentials](authenticate-federated-msi.md).

# Available Tokens
$script:_EntraTokens = @{}

# Endpoint Configuration for Requests
$script:_EntraEndpoints = @{}

# Plugins for automatic processing of Federated Authentication in the correct context
$script:_FederationProviders = @{}

# The default service to connect to
$script:_DefaultService = 'Graph'

# The different ways to handle throttling errors
$script:_ThrottlingHandlers = @{}
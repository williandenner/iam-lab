<#
.SYNOPSIS
  Exporta as configurações de segurança do tenant para arquivos JSON.
.NOTES
  Permissões de aplicativo necessárias:
  - Organization.Read.All: ler os dados da organização
  - Policy.Read.All: ler Acesso Condicional e métodos de autenticação
#>
param(
    [Parameter(Mandatory)] [string] $ClientId,
    [Parameter(Mandatory)] [string] $TenantId,
    [Parameter(Mandatory)] [string] $CertificateThumbprint,
    [string] $OutputPath = ".\exports"
)

# 1. Conectar como o app (app-only, com certificado)
Connect-MgGraph -ClientId $ClientId -TenantId $TenantId -CertificateThumbprint $CertificateThumbprint -NoWelcome

# 2. Criar uma pasta com data e hora para este export
$pasta = Join-Path $OutputPath (Get-Date -Format "yyyy-MM-dd_HHmm")
New-Item -ItemType Directory -Path $pasta -Force | Out-Null
Write-Host "Exportando para $pasta"


# 3. Dados da organização
Get-MgOrganization |
    Select-Object DisplayName, Id, VerifiedDomains, CreatedDateTime |
    ConvertTo-Json -Depth 5 |
    Out-File (Join-Path $pasta "organization.json") -Encoding utf8

# 4. Políticas de Acesso Condicional
$ca = Get-MgIdentityConditionalAccessPolicy -All
ConvertTo-Json -InputObject @($ca) -Depth 10 |
    Out-File (Join-Path $pasta "conditional-access.json") -Encoding utf8
Write-Host "Acesso Condicional: $(@($ca).Count) políticas"

# 5. Política de métodos de autenticação
Get-MgPolicyAuthenticationMethodPolicy |
    ConvertTo-Json -Depth 10 |
    Out-File (Join-Path $pasta "authentication-methods.json") -Encoding utf8

# 6. Desconectar
Disconnect-MgGraph | Out-Null
Write-Host "Export concluído."


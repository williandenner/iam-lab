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
$ErrorActionPreference = 'Stop'   # erros de comandos comuns do PowerShell interrompem o script

# 1. Conectar como o app (app-only, com certificado)
Connect-MgGraph -ClientId $ClientId -TenantId $TenantId -CertificateThumbprint $CertificateThumbprint -NoWelcome -ErrorAction Stop

try {
    # 2. Criar uma pasta com data e hora para este export
    $pasta = Join-Path $OutputPath (Get-Date -Format "yyyy-MM-dd_HHmm")
    New-Item -ItemType Directory -Path $pasta -Force | Out-Null
    Write-Host "Exportando para $pasta"

    # 3. Dados da organização
    Get-MgOrganization -ErrorAction Stop |
        Select-Object DisplayName, Id, VerifiedDomains, CreatedDateTime |
        ConvertTo-Json -Depth 5 |
        Out-File (Join-Path $pasta "organization.json") -Encoding utf8

    # 4. Políticas de Acesso Condicional
    $ca = Get-MgIdentityConditionalAccessPolicy -All -ErrorAction Stop
    ConvertTo-Json -InputObject @($ca) -Depth 10 |
        Out-File (Join-Path $pasta "conditional-access.json") -Encoding utf8
    Write-Host "Acesso Condicional: $(@($ca).Count) políticas"

    # 5. Política de métodos de autenticação
    Get-MgPolicyAuthenticationMethodPolicy -ErrorAction Stop |
        ConvertTo-Json -Depth 10 |
        Out-File (Join-Path $pasta "authentication-methods.json") -Encoding utf8

    Write-Host "Export concluído."
}
finally {
    # 6. Desconectar sempre, mesmo se der erro
    Disconnect-MgGraph | Out-Null
}
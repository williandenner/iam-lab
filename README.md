# iam-lab

Lab pessoal de Identity and Access Management com Microsoft Entra ID.
Objetivo: praticar, documentar e automatizar o que um engenheiro de IAM faz no dia a dia.

> Ambiente de laboratório, em tenant de teste. Não contém dados de nenhuma empresa.

## Estrutura

| Pasta | Conteúdo |
|---|---|
| `semana01/` | Decisões (ADR) da semana 1 |
| `Infra/` | Scripts que exportam e recriam o tenant |

## Semana 1 — Fundamentos e acesso app-only

**Problema:** antes de criar políticas de segurança, o tenant precisa de um acesso de emergência que não possa ser trancado, e a automação precisa de uma identidade própria, sem usar a senha de um admin.

**O que construí**
- 2 contas de emergência (break-glass): só na nuvem, Global Admin permanente, excluídas do Acesso Condicional por um grupo role-assignable, com passkey resistente a phishing. Decisão em [`semana01/break-glass.md`](semana01/break-glass.md).
- App registration `iam-lab-automation` com autenticação por certificado (fluxo OAuth 2.0 client credentials), sem segredo de cliente.
- Permissões mínimas de aplicativo: `Organization.Read.All` e `Policy.Read.All`.
- Script [`Infra/Export-TenantConfig.ps1`](Infra/Export-TenantConfig.ps1) que exporta organização, Acesso Condicional e métodos de autenticação para JSON.

**Como provei que funciona**
- Login com passkey nas duas contas de emergência.
- Token do app lido localmente: `aud` = Graph, `roles` = só as permissões concedidas, `idtyp` = app.
- Teste negativo: `Get-MgUser` retornou **403**, porque o app não tem permissão para ler usuários (autenticação ok, autorização negada).
- O export encontrou 6 políticas de Acesso Condicional, e confirmei que as contas de emergência estão excluídas das 2 que estão ligadas.

**Como reproduzir**
1. Criar um app registration single tenant e carregar a parte pública de um certificado.
2. Conceder `Organization.Read.All` e `Policy.Read.All` (permissões de aplicativo) com consentimento do admin.
3. Rodar:
   ```powershell
   .\Infra\Export-TenantConfig.ps1 -ClientId "<client-id>" -TenantId "<tenant-id>" -CertificateThumbprint "<thumbprint>"
   ```
4. Os arquivos saem em `exports/`, que fica fora do Git pelo `.gitignore`.

## Segurança do repositório
- Nenhum segredo, chave privada, ID de tenant ou export vai para o Git (ver `.gitignore`).
- A chave privada do certificado é não exportável e fica só na máquina do lab.

**O que quebrei e consertei**
- Revoguei de propósito o consentimento do `Policy.Read.All` e rodei o export.
- Resultado: 403 nas políticas, mas o script **continuou** e salvou o Acesso Condicional como lista vazia, um export errado com cara de certo.
- Primeira correção (`$ErrorActionPreference = 'Stop'`) **não funcionou**: os cmdlets do Graph vêm de um módulo e não herdam essa preferência do script.
- Correção que funcionou: `-ErrorAction Stop` em cada cmdlet do Graph, mais `try/finally` para sempre desconectar.
- Teste: sem a permissão, o script para no erro e não diz "concluído". Com a permissão restaurada, exporta as 6 políticas.
- Lição: um script que falha em silêncio é pior que um que para com erro.
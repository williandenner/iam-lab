# ADR 001 — Contas de emergência (break-glass)

## Problema
[O que acontece se uma política de Acesso Condicional trancar todos os admins fora do tenant?]

## Decisão
- 2 contas só na nuvem, no domínio <tenant>.onmicrosoft.com
- Administrador Global ativo e permanente, atribuído direto
- Grupo CA-Exclude-EmergencyAccess (role-assignable) para excluir do Acesso Condicional
- MFA: passkey ligada ao dispositivo, no Microsoft Authenticator
- TAP usada só no registro e apagada depois

## Por quê
- Domínio .onmicrosoft.com e não o personalizado: [...]
- Passkey e não push ou SMS: [...]
- Grupo role-assignable: [...]

## Riscos aceitos
- As duas passkeys estão no mesmo iPhone. Se eu perder o celular, perco as duas. Mitigação futura: [...]
- Ainda não há alerta de login dessas contas. Fica para a semana 6 (Log Analytics).

## Como testei
Login com passkey nas duas contas, em janela anônima, em 24/11/2026.
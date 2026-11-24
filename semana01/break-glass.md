# ADR 001 — Contas de emergência (break-glass)

## Problema
O que acontece se uma política de Acesso Condicional trancar todos os admins fora do tenant? O problema é o que acontece sem elas: nenhum admin entra, ninguém consegue desfazer a política e você depende do suporte da Microsoft, que pode levar dias.

## Decisão
- 2 contas só na nuvem, no domínio <tenant>.onmicrosoft.com
- Administrador Global ativo e permanente, atribuído direto
- Grupo CA-Exclude-EmergencyAccess (role-assignable) para excluir do Acesso Condicional
- MFA: passkey ligada ao dispositivo, no Microsoft Authenticator
- TAP usada só no registro e apagada depois

## Por quê
- Domínio .onmicrosoft.com e não o personalizado: O motivo é que o .onmicrosoft.com é da Microsoft e nunca vence.
- Passkey e não push ou SMS: a passkey só funciona no site verdadeiro da Microsoft. Numa página falsa ela não responde, então não dá para rouba 
- Grupo role-assignable: só um Global Admin ou um Privileged Role Admin consegue mudar quem está nesse grupo. Sem isso, um admin de grupos poderia se colocar na exclusão e escapar do Acesso Condicional.

## Riscos aceitos
- As duas passkeys estão no mesmo iPhone. Se eu perder o celular, perco as duas. Mitigação futura: [guardar a passkey da emergencia02 em outro aparelho, como uma chave FIDO2 física ou um segundo celular, em outro lugar.]
- Ainda não há alerta de login dessas contas. Fica para a semana 6 (Log Analytics).

## Como testei
Login com passkey nas duas contas, em janela anônima, em 24/11/2026.
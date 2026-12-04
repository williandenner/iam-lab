# Runbook — erros de SSO SAML no Microsoft Entra ID

Erros encontrados ao integrar o Microsoft Entra SAML Toolkit (app da galeria) no lab.
Formato: sintoma → causa → como confirmar → solução.

## 1. AADSTS50105 — usuário não atribuído
- **Sintoma:** tela da Microsoft com "AADSTS50105 ... is blocked because they are not a direct member of a group with access, nor had access directly assigned".
- **Causa:** o app tem "Atribuição necessária = Sim" e o usuário não está atribuído (nem direto, nem por grupo).
- **Como confirmar:** Aplicativos empresariais → app → Usuários e grupos.
- **Solução:** atribuir o usuário ou, melhor, um grupo. Nunca trocar "Atribuição necessária" para Não só para "resolver".

## 2. Global Admin passa pela trava de atribuição
- **Sintoma:** uma conta de admin não atribuída recebe asserção e entra no app.
- **Causa (conclusão do lab):** neste tenant, a conta com Global Admin passou pela trava, enquanto um usuário comum foi bloqueado com AADSTS50105.
- **Como confirmei:** experimento controlado: mesmo app, o usuário comum foi bloqueado e o Global Admin passou; o app não tem dono (owner), então essa hipótese foi descartada.
- **Risco:** admin permanente acessa apps que deveriam ser restritos.
- **Mitigação:** zero Global Admin permanente (PIM, semana 5).

## 3. Testar com a conta errada
- **Sintoma:** a asserção traz o NameID de outro usuário (a conta de admin, em vez do usuário de teste).
- **Causa:** o navegador reaproveitou uma sessão do Entra já aberta, sem pedir login.
- **Como confirmar:** ler o NameID da asserção ou ver o usuário no log de entrada do app.
- **Solução:** fechar todas as janelas anônimas e testar numa nova.

## 4. Identificador do app trocado com o identificador do Entra
- **Sintoma:** o app recusa a asserção ou a configuração não fecha.
- **Causa:** existem dois identificadores. O **Identificador (Entity ID)** é do app e vai na Configuração Básica do Entra. O **Identificador do Microsoft Entra** (`https://sts.windows.net/<tenant>/`) é do Entra e vai na configuração do app.
- **Solução:** conferir de que lado cada valor deve ficar.

## 5. Download do certificado SAML desabilitado
- **Sintoma:** os links "Baixar" da seção Certificados SAML ficam cinza.
- **Causa:** o portal só libera o download depois que a Configuração Básica de SAML é salva.
- **Solução:** salvar a Configuração Básica (mesmo com valores provisórios), baixar o certificado e corrigir os valores depois.

## 6. Erro 403 "This web app is stopped" depois do login
- **Sintoma:** depois do login, a página do app mostra erro 403.
- **Causa:** o **app** está fora do ar. O Entra fez a parte dele.
- **Como confirmar:** a barra de endereço mostra a URL de resposta do app (`/SAML/Consume/...`), e o DevTools mostra a asserção sendo enviada (POST com SAMLResponse).
- **Lição:** um erro depois do redirecionamento para o app é problema do app, não do Entra.


## Como ler uma asserção
1. Capturar o SAMLResponse no DevTools (aba Rede → POST para a URL de resposta → Carga).
2. Decodificar o Base64 no PowerShell, na máquina local (nunca em site de terceiros).
3. Conferir: Issuer, Audience, NameID e formato, Recipient, validade (NotOnOrAfter), assinatura e atributos.

## 7. AADSTS50011 — URL de resposta não confere
- **Sintoma:** depois do login (usuário, senha e MFA), o Entra mostra: "The reply URL '...' specified in the request does not match the reply URLs configured for the application". Nenhuma asserção é enviada ao app.
- **Causa:** o app pediu a resposta num endereço que não está cadastrado na URL de Resposta do Entra (barra a mais, http x https, ID diferente, URL nova do fornecedor).
- **Como confirmar:** comparar a URL citada na mensagem com Logon único → Configuração Básica → URL de Resposta.
- **Solução:** confirmar com o fornecedor que a URL é legítima e cadastrar exatamente ela.
- **Por que o Entra bloqueia:** se aceitasse qualquer endereço, um atacante poderia receber a asserção da vítima. O Entra só entrega a asserção em URLs cadastradas pelo admin; no teste, o bloqueio veio depois do login, antes de qualquer envio.

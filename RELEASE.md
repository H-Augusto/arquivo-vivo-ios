# Publicar no TestFlight sem um Mac

O app e o widget compilam e passam nos testes no GitHub Actions. Para instalar na iPhone da
Laura falta a conta Apple Developer, um certificado de distribuição e o envio para a App
Store Connect. Tudo isso pode ser feito do Linux/Windows, pelo site da Apple, OpenSSL e o
workflow `TestFlight`.

## Gate de tempo

- **30/12** — conta Apple Developer ativa (G1).
- **04/01** — build enviado para a App Store Connect (G2).
- **07/01 12h** — link público do TestFlight funcionando (G3).

Se um gate atrasar, a entrega de 08/01 é o PWA. O widget pode chegar depois.

## 1. Conta e identificadores

1. Assine o Apple Developer Program (US$ 99) em <https://developer.apple.com/programs/>.
2. Em **Certificates, Identifiers & Profiles → Identifiers**, registre:
   - `com.hugusto.arquivovivo` (app)
   - `com.hugusto.arquivovivo.widget` (extensão)
3. Em **App Groups**, crie `group.com.hugusto.arquivovivo` e marque essa capacidade nos
   dois App IDs acima. Sem isso, o widget não consegue ler as fotos do app.
4. Se quiser trocar o identificador, mude `bundleIdPrefix`/`PRODUCT_BUNDLE_IDENTIFIER` em
   `project.yml`, o App Group em `App/ArquivoVivo.entitlements` e
   `Widget/Widget.entitlements` antes de continuar.

## 2. Certificado de distribuição (pelo Linux/Windows)

No computador, com OpenSSL:

```bash
openssl req -new -newkey rsa:2048 -nodes \
  -keyout distribution.key \
  -out distribution.csr \
  -subj "/CN=Arquivo Vivo Distribution/emailAddress=SEU_EMAIL"
```

No portal da Apple, em **Certificates → + → Apple Distribution**, envie o
`distribution.csr` e baixe o `.cer`. Depois:

```bash
openssl x509 -inform DER -in distribution.cer -out distribution.pem
openssl pkcs12 -export \
  -inkey distribution.key \
  -in distribution.pem \
  -out distribution.p12 \
  -name "Apple Distribution"
base64 -w0 distribution.p12 > distribution.p12.b64
```

Guarde `distribution.key` e a senha do `.p12`. Se o `security import` do runner reclamar,
gere de novo com `-legacy` no comando `pkcs12`.

## 3. App Store Connect

1. Em <https://appstoreconnect.apple.com>, crie o app:
   - Plataforma: iOS
   - Nome: **Arquivo Vivo**
   - Idioma principal: Português (Brasil)
   - Bundle ID: `com.hugusto.arquivovivo`
   - SKU: `arquivo-vivo`
2. Em **Users and Access → Integrations → App Store Connect API**, gere uma chave com
   papel **App Manager**. Baixe o `.p8` (só é possível baixar uma vez), anote o **Key ID**
   e o **Issuer ID**.
3. Codifique a chave:

```bash
base64 -w0 AuthKey_XXXXXXXXXX.p8 > asc-key.b64
```

## 4. Secrets no GitHub

No repositório `arquivo-vivo-ios` → **Settings → Secrets and variables → Actions**:

| Secret | Valor |
| --- | --- |
| `APPLE_TEAM_ID` | Team ID (10 caracteres, no canto da conta Apple) |
| `BUILD_CERTIFICATE_BASE64` | conteúdo de `distribution.p12.b64` |
| `P12_PASSWORD` | senha escolhida ao gerar o `.p12` |
| `KEYCHAIN_PASSWORD` | uma senha qualquer para o keychain temporário |
| `ASC_KEY_ID` | Key ID da API |
| `ASC_ISSUER_ID` | Issuer ID da API |
| `ASC_KEY_BASE64` | conteúdo de `asc-key.b64` |

## 5. Enviar

1. Abra **Actions → TestFlight → Run workflow** no repositório.
2. O workflow gera o projeto, arquiva com assinatura automática, exporta o `.ipa` e envia
   pelo `altool`.
3. Em alguns minutos o build aparece em **TestFlight → Builds** (pode ficar em
   “Processing” por 10–30 min).

Se a assinatura automática não criar os perfis, confira se os App IDs e o App Group
existem no portal e se a chave da API tem papel App Manager. A alternativa manual é criar
dois perfis App Store (app e widget) e usar `ExportOptions.plist` com `signingStyle`
manual e o mapa `provisioningProfiles`.

## 6. TestFlight externo e link público

1. Em **TestFlight → Informações de teste**, preencha descrição, e-mail de contato e o que
   testar.
2. Crie um grupo externo (por exemplo **Laura**) e adicione o build.
3. Envie para revisão beta. A primeira build externa passa por uma revisão curta da Apple.
4. Depois de aprovada, ative **Link público** no grupo e mande esse link para a Laura.
   Ela instala o TestFlight pela App Store, abre o link e instala o Arquivo Vivo.

O build expira em 90 dias. Para o presente durar, o PWA continua sendo o arquivo principal;
o widget é o extra.

## 7. Configurar o conteúdo no app nativo

Ao abrir o app pela primeira vez:

1. **Ajustes → Arquivo publicado**.
2. Informe o endereço do Cloudflare Pages e a senha do `.avivo`.
3. **Buscar novidades**.
4. Adicione o widget: toque e segure a Tela de Início → **+** → **Arquivo Vivo**.

Se algo falhar, o `.avivo` também pode ser importado em **Ajustes → Backup**.

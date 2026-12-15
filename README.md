# Arquivo Vivo — iOS

Companheiro nativo do PWA do Arquivo Vivo: um app mínimo para instalar via TestFlight e um
widget de Tela de Início com a foto do dia. Lê **o mesmo `.avivo` criptografado** publicado
para o PWA, com o mesmo endereço e a mesma senha.

O código nativo não contém fotos, cartas nem senhas. O conteúdo é baixado em tempo de
execução e guardado no app group do aparelho.

## O que já existe

- App SwiftUI com Hoje, Memórias, detalhe da foto e Ajustes.
- Leitor do arquivo `.avivo` em Swift: PBKDF2-HMAC-SHA256 (250.000 rodadas) + AES-GCM,
  compatível com o arquivo exportado pelo modo autor do PWA.
- Sincronização com o host estático (`latest.json` + `.avivo`) e importação manual pelo
  seletor de arquivos, para quando não houver rede.
- App Group `group.com.hugusto.arquivovivo` para o app e o widget lerem o mesmo conteúdo.
- Widget small/medium/large com foto, legenda, data, coleção e Sombra; escolha da coleção
  por App Intents; toque abre a memória no app.
- Tema por estação (hemisfério norte) nas quatro paletas do PWA.
- Testes: abertura do arquivo gerado pelo PWA, senha errada, limites das estações e
  snapshots renderizados dos três tamanhos de widget + estados vazios.

O que fica só no PWA por enquanto: leitura das cartas com data, mensagens diárias e o modo
autor. O app nativo é o veículo do widget e das fotos.

## Estrutura

```
project.yml              projeto XcodeGerado (XcodeGen)
App/                     app SwiftUI, sync, ajustes
Widget/                  configuração do widget e App Intents
Shared/                  modelos, criptografia, armazenamento, tema, views do widget
Tests/                   testes e fixture .avivo gerada pelo PWA
.github/workflows/ios.yml build + testes + snapshots no macOS
.github/workflows/testflight.yml arquivo + envio ao TestFlight (manual)
RELEASE.md               passo a passo de conta, certificado, secrets e TestFlight
```

## Rodar localmente (precisa de macOS + Xcode 15+)

```bash
brew install xcodegen xcbeautify
xcodegen generate
open ArquivoVivo.xcodeproj
```

No Xcode, escolha seu time em **Signing & Capabilities** para o app e para a extensão, e
confirme o App Group `group.com.hugusto.arquivovivo` nos dois alvos. O identificador
`com.hugusto.arquivovivo` pode ser trocado; a extensão precisa ser `...arquivovivo.widget`.

```bash
xcodebuild test \
  -project ArquivoVivo.xcodeproj \
  -scheme ArquivoVivo \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

Os snapshots dos widgets saem em `snapshots/` na raiz. No CI eles viram um artifact.

## Conteúdo

Em **Ajustes**, informe:

- o endereço publicado que contém `latest.json` (o mesmo do PWA);
- a senha usada para gerar o `.avivo`.

Depois toque **Buscar novidades**. O app também tenta atualizar sozinho na abertura, sem
interromper nada se falhar. Também é possível importar um `.avivo` pelo seletor de arquivos.

## Widget

1. Instale o app pelo TestFlight e abra uma vez para baixar o conteúdo.
2. Toque e segure a Tela de Início → **+** → **Arquivo Vivo**.
3. Escolha Pequeno, Médio ou Grande.
4. Toque no widget em edição para escolher a coleção (ou deixe em branco para todas).

A foto troca à meia-noite (horário local) e o toque abre `arquivovivo://memoria/<id>`.

## CI

O workflow `ios` roda a cada push em `macos-15`: instala XcodeGen, gera o projeto, testa no
simulador e publica `snapshots/`. É assim que o projeto é validado sem um Mac em casa.

## Caminho até o TestFlight

- **30/12** — conta Apple Developer ativa (gate G1).
- **04/01** — build externo enviado (gate G2).
- **07/01 12h** — link público do TestFlight funcionando (gate G3).

Sem os gates, a entrega de 08/01 é o PWA, que já está pronto. O widget chega depois.

O caminho escolhido é o workflow manual `TestFlight`: `xcodebuild` com assinatura
automática, `-exportArchive` e `xcrun altool`, autenticado por uma chave da App Store
Connect. Não precisa de Mac em casa, só da conta Apple e dos secrets descritos em
[RELEASE.md](RELEASE.md).

## Privacidade

Sem contas, analytics ou rastreamento. A senha do arquivo fica nas preferências locais do
app group (o mesmo compromisso do PWA, que embute a senha no build para atualizar sozinho);
o `.avivo` continua criptografado no servidor. Para trocar a senha, gere um arquivo novo no
modo autor do PWA e atualize o endereço/senha aqui.

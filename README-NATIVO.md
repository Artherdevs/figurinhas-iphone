# Aplicativo nativo Figurinhas

Este repositório agora contém uma primeira base nativa em SwiftUI, além da versão web (PWA).

## Compilação pelo GitHub

1. Abra a aba **Actions** deste repositório.
2. Se necessário, habilite GitHub Actions.
3. Abra o workflow **iOS build** e toque em **Run workflow**.
4. Quando terminar, baixe o artefato **Figurinhas-iOS-Simulador**.

**Importante:** o artefato atual é compilado para o simulador iOS. Não instala em um iPhone físico. Para instalar no iPhone é necessário assinar o aplicativo com uma identidade de desenvolvimento Apple e provisionar o dispositivo.

## Estado atual

- Aplicativo nativo SwiftUI.
- Seleção de fotos pela Fototeca.
- Prévia com zoom.
- Exportação de imagem PNG 512 × 512 com fundo transparente.
- Compartilhamento pelo menu do iOS.

## Próxima etapa

Integrar o formato de pacote e o fluxo de importação oficial do WhatsApp. A exportação de uma imagem isolada não equivale a adicionar um pacote de figurinhas ao WhatsApp.

Referência oficial: https://github.com/WhatsApp/stickers

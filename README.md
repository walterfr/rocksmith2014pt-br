# Rocksmith 2014 Remastered - Tradução PT-BR

[![Pride Versioning 0.3.0](https://img.shields.io/badge/versioning-PrideVer%200.3.0-ff69b4)](https://pridever.org/)
[![Licença MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Projeto de tradução colaborativa do **Rocksmith 2014 Remastered (PC/Steam)** para o **Português do Brasil (PT-BR)**.

Este projeto traduziu mais de 20.000 linhas de texto, menus, missões, lições e modos de jogo (incluindo o Guitarcade, Score Attack, Riff Repeater e menus de afinação) para o nosso idioma, além de adaptar os termos musicais para o contexto correto (como *bend*, *hammer-on*, *pull-off*, *palhetada*, *escala* e afins).

## 🆕 Versão mais recente

A versão [v2.1.1](https://github.com/walterfr/rocksmith2014pt-br/releases/tag/v2.1.1) traz um instalador que preserva as músicas do disco. Os textos são os mesmos da v2.1.0.

A versão [v2.1.0](https://github.com/walterfr/rocksmith2014pt-br/releases/tag/v2.1.0) unificou o trabalho da comunidade:
- Incorporação da massiva revisão de **~15.600 linhas** (reescrita natural de lições, tutoriais, falas do narrador e descrições técnicas) contribuída pelo usuário [LoadedWaif (u/LongjumpingLimit9141)](https://www.reddit.com/user/LongjumpingLimit9141/) no Reddit.
- Restauração de nomes oficiais de equipamentos, pedais, modelos de guitarras e marcas (*Marshall*, *Orange*, *Epiphone*, *Gibson*, *Rocksmith*, *Guitarcade*).
- Refinamento de terminologias e correções cirúrgicas de jargões musicais (*headstock*, *pino da correia*, *corda solta*, *FUNK DE ESTÚDIO*, zonas de afinação).

## 📥 Como Instalar

O instalador troca **somente os textos** dentro do `cache.psarc` do seu próprio jogo e guarda o original em `cache.psarc.backup`. Se você usa o RSMods, ele também é sincronizado.

1. Acesse a aba de **[Releases](https://github.com/walterfr/rocksmith2014pt-br/releases)**.
2. Baixe o arquivo `rocksmith2014pt-br-instalador-*.zip` da versão mais recente.
3. Extraia o ZIP **inteiro** para uma pasta qualquer.
4. Feche o jogo e dê dois cliques em `Instalar.bat`. A pasta do jogo é localizada automaticamente.
5. **Já usava o `cache.psarc` pronto das versões até a v2.1.0?** Ele pode fazer sumir músicas do disco (como *Everlong*). Antes de instalar, deixe o seu original na pasta do jogo com o nome `cache.psarc.backup`. Se não tiver mais o original, use *Verificar integridade dos arquivos* na Steam.
6. **Configuração de Idioma na Steam (Obrigatório):**
   - Na sua Biblioteca Steam, clique com o botão direito em **Rocksmith 2014 Edition - Remastered** e vá em **Propriedades**.
   - Na aba **Geral** (ou **Idioma**), selecione **Espanhol (Espanha)**.
   - *(A tradução substitui intencionalmente a coluna de espanhol para não quebrar os hooks e a compatibilidade do RSMods. Se deixar em inglês na Steam, o jogo abrirá em inglês).*
7. Inicie o jogo. Ele estará 100% em Português do Brasil!

*(Para desinstalar: apague o `cache.psarc` e renomeie `cache.psarc.backup` para `cache.psarc`. Com RSMods, faça o mesmo com `RSMods\CustomMods\maingame.csv.backup`).*

## 🎸 Status da Tradução

- **Menus e Interface:** 100%
- **Guitarcade / Score Attack:** 100%
- **Lições e Tutoriais (Textos):** 100%
- **Missões:** 100%
- **Termos Musicais:** 100% Adaptados

## 🏳️‍🌈 Versionamento (Pride Versioning 0.3.0)

Este projeto adota a especificação [Pride Versioning 🏳️‍🌈 0.3.0](https://pridever.org/).
O formato de versão segue `PROUD.DEFAULT.SHAME`:
- **PROUD (Orgulho):** Incrementado quando lançamos novidades das quais temos imenso orgulho e satisfação.
- **DEFAULT (Padrão):** Incrementado em lançamentos do dia a dia, melhorias incrementais e revisões regulares.
- **SHAME (Vergonha):** Incrementado em correções emergenciais, hotfixes de bugs embaraçosos ou gambiarras necessárias para contornar limitações da engine.

## 🤝 Quer ajudar a melhorar?

A tradução já passou por revisões automáticas, mas alguns textos podem ficar estranhos no contexto do jogo, estourar o limite de tamanho da tela ou possuir erros de digitação. 

Qualquer pessoa pode contribuir sugerindo melhorias nos textos! Consulte o arquivo [CONTRIBUTING.md](CONTRIBUTING.md) para saber como corrigir um texto e enviar sua contribuição.

## 💖 Apoie o projeto

A tradução do Rocksmith 2014 Remastered é gratuita e de código aberto. Se ela te ajudou, considere apoiar o desenvolvimento — qualquer contribuição ajuda a manter e melhorar o projeto:

- ❤️ [GitHub Sponsors](https://github.com/sponsors/walterfr)
- ☕ [Ko-fi](https://ko-fi.com/walterfr)
- ☕ [Buy Me a Coffee](https://buymeacoffee.com/walterfr)

### Pix (Brasil)

Escaneie o QR code no app do seu banco, ou use a chave copia e cola abaixo:

![Pix QR Code](https://raw.githubusercontent.com/walterfr/UltraStarKaraokeMaker/main/docs/pix-qr.png)

```text
00020101021126400014br.gov.bcb.pix0118walterfr@gmail.com5204000053039865802BR5915WALTER REBOUCAS6009FORTALEZA62070503***63045603
```

## ⚠️ Isenção de Responsabilidade

Este projeto é feito por fãs e não possui qualquer vínculo com a Ubisoft ou a Steam. Modificar arquivos do jogo é por sua conta e risco, mas este mod afeta **apenas os textos de interface** e não altera nada relacionado a progresso, conquistas ou proteção anti-trapaça.

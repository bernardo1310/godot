# Warrior Slasher

## Jogar

1. Abra `project.godot` no Godot 4.7 e pressione **F5**.
2. No menu inicial, **Jogar** abre a fase 1; **Fases** permite escolher uma das três fases; **Sair** fecha o jogo.
3. **A/D ou setas**: mover. **Espaço/W/seta para cima**: pular. **Mouse 1**: atacar na direção do cursor.
4. Colete todas as moedas e derrote todos os inimigos para liberar a bandeira verde. Alcance a bandeira e clique em **Próxima fase**. Vencer a terceira fase permite jogar novamente desde a primeira.
5. Use **Esc/P** ou o botão **Pausar** durante a partida. O menu de pausa oferece continuar, reiniciar, menu inicial e sair. A tela inicial não tem pausa.
6. Vida zero ou queda causam derrota. Reiniciar restaura vida, moedas e inimigos. Entrar em outra fase começa com vida cheia.

## Combate

- O herói começa com **100 de vida**. Cada golpe causa **30 de dano**, com intervalo de **0,38 s**. É possível atacar andando ou pulando.
- Receber dano empurra o personagem e concede **0,70 s** de proteção, indicada pelo efeito piscando.
- Bandidos e esqueletos patrulham as plataformas e atacam quando o herói se aproxima. Eles mostram **!** por **0,38 s** antes de golpear, dando tempo para atacar ou desviar. Acertar um inimigo interrompe sua preparação.
- Inimigos comuns têm **60 de vida**; esqueletos da terceira fase têm **90**. O dano dos inimigos é 12, 15 e 18 nas fases 1, 2 e 3.
- Há 4, 5 e 6 inimigos nas três fases. O HUD mostra vida, moedas e inimigos derrotados.
- A pausa congela movimento, golpes, preparação dos inimigos, efeitos e sons da partida.

## Editar cenas e personagens

- `jogo/main/main_menu.tscn`: menu simplificado com título e botões visíveis em `Centro/Painel/Coluna`. `main_menu.gd` conecta os botões.
- `jogo/scenes/player/boneco.tscn`: herói. `enaldinho.gd` controla movimento, espada, dano e vida. Velocidade, vida, dano e intervalo dos golpes podem ser ajustados no Inspector.
- `jogo/scenes/enemies/inimigo.tscn`: inimigo base. `inimigo.gd` desenha e anima os personagens com formas 2D.
- Nas fases, selecione cada instância em **Inimigos** para editar tipo, vida, dano, velocidade e os limites horizontais da patrulha.
- `jogo/scenes/levels/fase.gd`: moedas, inimigos, objetivo e transições. Edite `numero` e `proxima_fase` na raiz de cada fase; deixe `proxima_fase` vazia na última.
- Em **Terreno**, ajuste as plataformas e suas colisões. Adicione instâncias de `moeda.tscn` em **Moedas**; o total é calculado automaticamente.
- `jogo/scenes/ui/hud.gd`: indicadores, resultados e pausa. `medieval_theme.gd`: cores e estilo dos painéis e botões.

## Fundo medieval

- `jogo/scenes/background/medieval_background.tscn` é instanciada no menu e nas três fases.
- O céu se ajusta à janela. Montanhas, castelo e bosque usam **Parallax2D**, com velocidades horizontais 0.12, 0.30 e 0.55. O eixo vertical fica fixo para manter o horizonte durante os saltos.
- As ilustrações SVG editáveis ficam em `jogo/assets/background/`. A largura de cada camada e seu `repeat_size` são 2048 pixels.

## Áudio

- Os efeitos curtos foram gerados para o projeto e ficam em `jogo/assets/audio/`.
- Todos usam **AudioStreamPlayer2D**: passos, pulo, pouso, espada, dano, moeda, morte dos inimigos, derrota, vitória, pausa e botões.
- Em `boneco.tscn`, selecione `SomPulo`, `SomMoeda`, `SomVitoria`, `SomDerrota`, `SomAtaque`, `SomDano`, `SomPasso` ou `SomPouso`. Arraste outro WAV/OGG para **Stream** ou ajuste **Volume dB** no Inspector.
- O inimigo tem seus próprios nós de ataque, dano, morte e passos. O som de morte termina antes de o inimigo desaparecer.
- O autoload **SonsUI** mantém os cliques audíveis durante trocas de cena e permite sons da interface com o jogo pausado. Os sons da partida herdam a pausa dos personagens.
- O botão Sair aguarda brevemente o clique antes de fechar o aplicativo.

## Backups

As versões anteriores foram preservadas nas pastas `backup_antes_das_fases`, `backup_menu_medieval_*`, `backup_audio_menu_*` e `backup_combate_*`.

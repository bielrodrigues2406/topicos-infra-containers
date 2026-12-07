# Módulo 0: VM × container

## Ideia central

Uma **VM** tem kernel próprio, que roda sobre hardware virtual gerenciado por um
hipervisor. Um **container** é um **processo comum do host**: o mesmo kernel
apenas mostra a ele uma visão recortada do sistema (namespaces) e limita o que
ele consome (cgroups). Não existe um segundo kernel nem hardware falso.

## Pontos que costumam cair

- **VM não é simulação.** As instruções do sistema convidado rodam direto na CPU
  real, com suporte de hardware (Intel VT-x, AMD-V); o hipervisor só intervém em
  operações privilegiadas. Emulação (executar cada instrução por software, como
  o QEMU faz entre arquiteturas diferentes) é outra coisa, bem mais lenta.
- **O host vê os processos do container.** O namespace restringe a visão num
  sentido só, como um espelho de sala de interrogatório. Num teste, o master do
  nginx era o PID 1 dentro do container e o PID 1599 no host.
- **Namespaces de PID são hierárquicos.** Um processo tem um número em cada
  nível, do seu namespace até o raiz. O filho não vê o pai; o pai vê os filhos.
- **Sem user namespace (padrão do Docker), o UID é o mesmo dentro e fora.** No
  teste, o UID 101 aparecia como `nginx` no container e `redis` no host: cada
  lado traduz o número com o próprio `/etc/passwd`. Root no container é root no
  host, só que com visão limitada.
- **Se o PID 1 do container morre, o container inteiro para.** O PID 1 é o
  "init" do namespace: ele adota e recolhe os processos órfãos. Sem ele, o
  kernel encerra todos os outros processos do namespace com SIGKILL. No teste,
  `kill -9` no PID do host derrubou os 4 workers e o container ficou
  `Exited (137)` (128 + 9, o número do SIGKILL).

## Consequências práticas

| | VM | Container |
| --- | --- | --- |
| Início | boot de um kernel (dezenas de segundos) | início de um processo (milissegundos a segundos) |
| Memória extra | kernel e sistema do convidado | quase nada |
| Sistema operacional | qualquer um (Windows numa máquina Linux) | precisa do mesmo kernel do host |
| Isolamento | fronteira de hardware virtual | fronteira do kernel compartilhado: uma falha no kernel afeta todos |

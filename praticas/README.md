# Práticas da Parte 1: containers por dentro

Quatro experimentos curtos que mostram, sem mágica, os recursos do kernel que o
Docker usa. Cada um leva poucos minutos num Ubuntu 22.04 ou mais novo.

Antes de começar, instale as ferramentas:

```bash
sudo apt update && sudo apt install -y docker.io busybox-static
```

> Os comandos das práticas 1 a 4 foram executados durante a preparação do
> trabalho e produziram as saídas indicadas. A conferência do `cpu.max` (prática
> 3) depende de cgroup v2, padrão no Ubuntu 22.04 ou mais novo, e não foi
> executada naquele ambiente, que usava cgroup v1.

## 1. Chroot: uma jaula de arquivos

Copiamos o BusyBox (um único programa que faz o papel de vários comandos
básicos) para uma pasta vazia e abrimos um shell com essa pasta como raiz.

```bash
mkdir -p /tmp/jaula/bin && cp /bin/busybox /tmp/jaula/bin/
```

```bash
sudo chroot /tmp/jaula /bin/busybox sh
```

Dentro da jaula, rode `/bin/busybox ls /`, depois `cd ..` duas vezes e
`/bin/busybox pwd`. A raiz continua sendo a pasta da jaula: só aparece `bin`, e
o `cd ..` não sai dela. Encerre com `exit`.

Agora veja a raiz de um container de verdade. Ela é uma montagem OverlayFS,
com as camadas da imagem em `lowerdir`:

```bash
docker run --rm alpine mount | grep overlay
```

**Por quê:** o chroot só troca a raiz de um processo. O Docker vai além e usa o
`pivot_root` dentro de um namespace de montagem próprio, para que não sobre
caminho de volta ao sistema de arquivos do host.

## 2. Namespaces: o processo que se acha sozinho

O `unshare` cria namespaces novos para um processo, sem Docker nenhum:

```bash
sudo unshare --pid --fork --uts --mount-proc bash
```

Dentro desse shell:

```bash
hostname teste && hostname && ps aux
```

O `ps` mostra o `bash` como PID 1 e mais nada do host. Saia com `exit` e rode
`hostname` de novo: o nome da máquina não mudou, porque a troca aconteceu só no
namespace UTS do shell.

No Docker é igual:

```bash
docker run --rm alpine ps aux
```

Saída esperada: uma única linha, `1 root ... ps aux`.

## 3. Cgroups: limite de memória e de CPU

Um container com limite de 64 MB tenta usar 100 MB:

```bash
docker run --name teste-mem --memory=64m --memory-swap=64m python:3.12-slim python -c "dados = 'a' * (100 * 1024 * 1024)"
```

```bash
docker inspect teste-mem --format '{{.State.OOMKilled}} {{.State.ExitCode}}' && docker rm teste-mem
```

Saída: `true 137`. O kernel acionou o OOM Killer, que encerrou o processo com
SIGKILL (128 + 9 = 137).

Para ver o limite de CPU virar arquivo do cgroup v2:

```bash
docker run --rm --cpus=0.5 alpine cat /sys/fs/cgroup/cpu.max
```

O esperado é `50000 100000`: o container pode usar 50 ms de CPU a cada 100 ms,
ou seja, meio núcleo.

**Por quê a diferença:** CPU é dividida em fatias de tempo, então quem passa do
limite só espera a próxima fatia (fica mais lento). Memória ocupada não pode
ser "devolvida" assim; a única saída do kernel é encerrar um processo.

## 4. Netfilter: as regras que o Docker cria

```bash
docker run -d --name web -p 8080:80 nginx:alpine
```

```bash
sudo iptables -t nat -L DOCKER -n && sudo iptables -t nat -L POSTROUTING -n
```

Saída (trecho):

```text
Chain DOCKER (2 references)
DNAT       6    --  0.0.0.0/0            0.0.0.0/0            tcp dpt:8080 to:172.17.0.2:80
Chain POSTROUTING (policy ACCEPT)
MASQUERADE  0    --  172.17.0.0/16        0.0.0.0/0
```

A regra DNAT desvia o que chega na porta 8080 do host para a porta 80 do
container. A MASQUERADE troca o IP do container pelo do host quando ele acessa
a internet. Limpe com:

```bash
docker rm -f web
```

Em instalações recentes do Docker que usam nftables em vez de iptables, as
regras aparecem com `sudo nft list ruleset`.

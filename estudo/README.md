# Guia de estudo

Roteiro para entender a matéria a ponto de explicar o trabalho e responder
perguntas. Cada módulo responde a um "por quê" e depende do anterior. As notas
de cada módulo entram nesta pasta conforme forem estudadas.

| # | Módulo | Pergunta central |
| --- | --- | --- |
| 0 | Processo, kernel, chamadas de sistema; VM × container | Por que um container é "só um processo"? |
| 1 | Docker → containerd → shim → runc; padrão OCI | Por que tantas camadas de software? |
| 2 | chroot, pivot_root, imagens em camadas, OverlayFS, volumes | Por que o container inicia rápido e perde dados? |
| 3 | Namespaces (PID, mount, rede, UTS, IPC, user) | Por que o container não vê o host, e por que isso não é uma VM? |
| 4 | Cgroups v2 (CPU, memória, pids) | Por que CPU fica lenta e memória mata o processo? |
| 5 | Rede: veth, bridge, iptables, NAT | Como um pacote chega na porta 80 do container? |
| 6 | Kubernetes: problema, arquitetura, laço de reconciliação | Por que declarar o estado em vez de rodar comandos? |
| 7 | Requests, limits, classes de QoS e escalonamento | Como o YAML vira cgroup? |
| 8 | HPA: fórmula, métricas, estabilização | Por que escalar por CPU e não por memória? |
| 9 | Armazenamento: PV, PVC, StatefulSet | Por que o banco não escala como a aplicação? |
| 10 | Simulado de banca | Perguntas difíceis, sem consulta |

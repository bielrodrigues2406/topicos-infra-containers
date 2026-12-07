# Tópicos em Infraestrutura: containers por dentro e CadernoCC no Kubernetes

Material do trabalho final da disciplina de Tópicos em Infraestrutura
(Bacharelado em Ciência da Computação, IFSP Câmpus Presidente Epitácio), de
Ian Freitas Negrão e Gabriel Rodrigues de Souza.

O trabalho tem duas partes:

1. **Funcionamento interno de containers Docker:** chroot e OverlayFS,
   namespaces, cgroups e Netfilter.
2. **Implantação do CadernoCC no Kubernetes:** limites de CPU, memória e
   armazenamento por container e escala automática com HPA, num cluster local
   com minikube.

| Pasta | Conteúdo |
| --- | --- |
| [praticas](praticas/) | Experimentos da Parte 1 para reproduzir num Ubuntu |
| [k8s](k8s/) | Manifestos e roteiro da Parte 2 |
| [figuras](figuras/) | Imagens do relatório e créditos; os diagramas têm o `.excalidraw` editável |
| [estudo](estudo/) | Guia de estudo da matéria |

O [CadernoCC](https://github.com/bielrodrigues2406/enade-cs-platform) é a
aplicação implantada na Parte 2. O código dele fica no repositório original;
este repositório guarda só o que é da disciplina.

# Central de Suporte

Ferramenta em PowerShell para o dia a dia do suporte técnico no Windows, com menu interativo:

| Opção | O que faz |
|-------|-----------|
| **1 — Inventário** | Nome do PC, fabricante, modelo, versão do Windows, processador, núcleos, memória RAM e placa de vídeo |
| **2 — Discos** | Tamanho e espaço livre de cada unidade, com **alerta quando o disco passa de 90% de uso** |
| **3 — Teste de rede** | Testa o roteador (gateway), a internet (8.8.8.8) e um site — descobre rápido onde a conexão caiu |
| **4 — Programas** | Lista todos os programas instalados com a versão |
| **5 — Relatório** | Gera um **relatório completo em HTML** na área de trabalho, pronto para enviar ou arquivar |

## Como usar

1. Baixe o arquivo `central-de-suporte.ps1`
2. Clique com o botão direito nele e escolha **Executar com o PowerShell**
3. Escolha a opção no menu

Se o Windows bloquear a execução de scripts, abra o PowerShell e rode uma vez:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

## Por que fiz

Trabalho com manutenção e suporte de computadores. Antes de formatar, trocar peças ou diagnosticar um problema, o técnico precisa levantar as informações da máquina e testar o básico — essa ferramenta junta tudo isso num menu só, sem instalar nada.

## Autor

**Danilo Machado Reis** — Auxiliar de TI | Suporte Técnico, Rio de Janeiro/RJ
Formado em Análise e Desenvolvimento de Sistemas (Estácio, 2022)

# Sistema de Controle de Produção - TechMaricá

Este repositório contém o projeto de banco de dados desenvolvido para a empresa **TechMaricá Indústria Eletrônica S.A.**, visando modernizar o controle de produção de equipamentos eletrônicos.

## 📋 Objetivo
O projeto tem como objetivo demonstrar domínio em SQL, cobrindo a criação de tabelas, manipulação de dados e automação de processos via banco de dados.

## 🛠️ Tecnologias Utilizadas
* **SGBD:** MySQL
* **Linguagem:** SQL (DDL, DML, DQL)

## 🗂️ Estrutura do Banco de Dados
O sistema é composto pelas seguintes entidades:
1.  **Funcionários:** Cadastro de colaboradores e responsáveis técnicos.
2.  **Máquinas:** Equipamentos utilizados na linha de produção.
3.  **Produtos:** Catálogo de itens eletrônicos (sensores, placas, etc.).
4.  **Ordens de Produção:** Registro das operações de fabricação (tabela fato).

## 🚀 Funcionalidades Implementadas

### 1. Estrutura (DDL)
Criação de tabelas com Chaves Primárias (PK), Chaves Estrangeiras (FK), restrições de unicidade (UNIQUE) e valores padrão (DEFAULT).

### 2. Manipulação de Dados (DML)
Script populado com dados realistas para testes.

### 3. Consultas Avançadas
* Relatórios com **JOINS** entre 4 tabelas.
* Funções de agregação (`COUNT`, `GROUP BY`).
* Manipulação de datas e strings.

### 4. Views
* `vw_resumo_producao`: Visão consolidada para gestores.

### 5. Stored Procedures
* `sp_registrar_ordem`: Automatiza a abertura de ordens de produção.

### 6. Triggers
* `trg_atualiza_status_conclusao`: Atualiza automaticamente o status da ordem para "FINALIZADA" assim que uma data de conclusão é inserida.

## 📦 Como Usar
1.  Clone este repositório.
2.  Abra o arquivo 'techmarica.sql` no seu cliente MySQL (Workbench, DBeaver, etc.).
3.  Execute todo o script para criar o banco e popular os dados.

---
**Autor:** [Herlon Viana Ferreira de Almeida - 202413733]
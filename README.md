# ENADE Analytics

![MySQL](https://img.shields.io/badge/MySQL-Database-4479A1)
![Power BI](https://img.shields.io/badge/Power%20BI-Analytics-F2C811)
![SQL](https://img.shields.io/badge/SQL-Data%20Management-336791)
![IFPR](https://img.shields.io/badge/IFPR-Projeto%20Integrador-00843D)

## Sobre o projeto

O ENADE Analytics é uma solução de Business Intelligence (BI)
desenvolvida como Projeto Integrador da disciplina de
Business Intelligence, do 6º período do curso de Gestão
da Informação do Instituto Federal do Paraná (IFPR).

O projeto tem como objetivo identificar lacunas de conhecimento
dos concluintes do curso por eixo temático do ENADE 2026,
utilizando técnicas de modelagem de dados, Data Warehouse
e visualização de indicadores.

A proposta busca aplicar os conhecimentos adquiridos na
disciplina de Business Intelligence a um contexto educacional,
transformando dados em informações relevantes para apoiar
a análise do desempenho acadêmico e a tomada de decisão.

O projeto tem como objetivo identificar lacunas de conhecimento
dos concluintes do curso de Gestão da Informação por eixo
temático do ENADE 2026.

## Apresentação do projeto

O vídeo explicativo apresentará a proposta do projeto,
a solução desenvolvida e os principais indicadores do dashboard.

**Vídeo em breve.**

## Entregáveis

| Entregável | Arquivo |
|---|---|
| Dashboard em PDF | [Visualizar PDF](dashboard/enade_analytics_dashboard.pdf) |
| Dashboard Power BI | [Arquivo PBIX](dashboard/enade_analytics_dashboard.pbix) |
| Script SQL completo | [Script SQL](database/script_enade_completo.sql) |
| Script de população | [Script SQL](database/02_popular_cursos_instituicoes.sql) |
| Backup do banco | [Backup SQL](database/backup/enade_completo_backup.sql) |
| Modelo relacional (OLTP) | [Modelo MWB](modeling/oltp/modelo_enade_oltp.mwb) |
| Modelo dimensional (DW) | [Modelo MWB](modeling/dw/modelo_enade_dw.mwb) |
| Vídeo explicativo | Em breve |

## Arquitetura da solução

```mermaid
flowchart LR
    A[Banco de Dados OLTP] --> B[Data Warehouse]
    B --> C[Power BI]
    C --> D[Análise dos eixos temáticos]
```

## Modelagem de dados

### Modelo relacional - OLTP

![Diagrama DER](modeling/oltp/diagrama_der_oltp.png)

[Modelo editável no MySQL Workbench](modeling/oltp/modelo_enade_oltp.mwb)

### Modelo dimensional - Data Warehouse

![Star Schema](modeling/dw/diagrama_star_schema_dw.png)

[Modelo editável no MySQL Workbench](modeling/dw/modelo_enade_dw.mwb)

## Dashboard

O dashboard foi desenvolvido utilizando o Microsoft Power BI,
com foco na análise das lacunas de conhecimento por eixo temático.

- [Visualizar dashboard em PDF](dashboard/enade_analytics_dashboard.pdf)
- [Acessar arquivo Power BI](dashboard/enade_analytics_dashboard.pbix)

## Tecnologias utilizadas

- MySQL
- MySQL Workbench
- SQL
- Data Warehouse
- Microsoft Power BI

## Estrutura do repositório

    enade-analytics/
    ├── database/
    │   └── backup/
    ├── modeling/
    │   ├── oltp/
    │   └── dw/
    ├── dashboard/
    ├── presentation/
    └── README.md

## Integrantes

- João Lima
- Alessandro Cordeiro
- Jackson Borges

## Identificação acadêmica

| Informação | Descrição |
|---|---|
| Instituição | Instituto Federal do Paraná (IFPR) |
| Curso | Gestão da Informação |
| Disciplina | Business Intelligence |
| Período | 6º período |
| Projeto | Projeto Integrador |
| Ano | 2026 |

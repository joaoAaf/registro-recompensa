## Sistema de Recompensas para Instituições de Ensino

O projeto é um Smart Contract em Solidity com propósito educacional, desenvolvido no contexto da formação **Residência em TIC 29 (Web 3.0)**.

O contrato simula um sistema de gamificação, no qual um administrador pode:

- Registrar usuários vinculando nome e carteira digital.
- Distribuir recompensas (pontos/tokens simulados).
- Consultar dados individuais e listar todos os usuários cadastrados.

Um possivel cenário de uso seria atuar como o motor principal de um sistema de incentivo para estudantes universitários.

Exemplo: Alunos do campus se registram no sistema associando suas identidades a uma carteira digital. Professores podem recompensar esses alunos por entregarem projetos de pesquisa ou participarem de eventos. Os saldos acumulados são transparentes, imutáveis e podem ser posteriormente trocados por benefícios ou créditos extras, sem risco de manipulação de dados em bancos centralizados.

## Tecnologias Utilizadas

- Solidity 0.8.28 - Linguagem de programação para smart contracts
- Hardhat 3.2.0 - Framework para desenvolvimento de smart contracts
- Viem 2.47.6 - Cliente Ethereum
- Node.js 22.20.0
- NPM 10.9.3

## Funcionalidades

- Registro de usuário com validação de nome:
  - Não permite nome vazio.
  - Não permite nome acima de 100 caracteres.
  - Não permite cadastro duplicado para a mesma carteira.
- Controle de acesso com `modifier`:
  - Apenas o administrador pode recompensar usuários.
  - Apenas o administrador pode listar todos os usuários.
- Recompensa de usuários registrados por saldo interno (`mapping`).
- Consulta individual com proteção de privacidade:
  - Apenas o próprio usuário ou o administrador podem consultar os dados.
- Emissão de eventos:
  - `UsuarioRegistrado`
  - `RecompensaAtribuida`

## Pré-requisitos

- **Node.js** (recomendado: versão LTS)
- **npm**
- Carteira com fundos de teste (apenas para deploy em testnet)
- Variáveis de ambiente/configuração para Sepolia:
  - `SEPOLIA_RPC_URL`
  - `SEPOLIA_PRIVATE_KEY`

## Guia de Instalação e Execução

### 1. Clonar o repositório

```bash
git clone git@github.com:joaoAaf/registro-recompensa.git
cd registro-recompensa
```

### 2. Instalar dependências

```bash
npm install
```

### 3. Rodar os testes automatizados

Executa os testes configurados no projeto (`hardhat test nodejs`):

```bash
npm test
```

## Deploy

### Deploy local (rede Hardhat simulada)

Usando o script definido no `package.json`:

```bash
npm run deploy
```

### Deploy em Sepolia (testnet)

1. Configure as variáveis necessárias:

```bash
npx hardhat keystore set SEPOLIA_RPC_URL
npx hardhat keystore set SEPOLIA_PRIVATE_KEY
```

2. Execute o deploy em Sepolia:

```bash
npx hardhat ignition deploy --network sepolia ./ignition/modules/Deploy.js
```

## Estrutura do Projeto

```text
registro-recompensa/
├── contracts/
│   └── RegistroUsuariosRecompesa.sol
├── ignition/
│   └── modules/
│       └── Deploy.js
├── scripts/
│   └── send-op-tx.ts
├── test/
│   └── RegistroUsuariosRecompensa.integration.test.js
├── .gitignore
├── hardhat.config.ts
├── package-lock.json
├── package.json
├── tsconfig.json
├── SAMPLE_HARDHAT_PROJECT.md
└── README.md
```

## Licença

Distribuído sob a licença **MIT**.

![Solidity](https://img.shields.io/badge/Solidity-0.8.28-363636?logo=solidity)
![Hardhat](https://img.shields.io/badge/Hardhat-3.2.0-FFF100?logo=ethereum&logoColor=000)
![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Sistema de Recompensas para Instituições de Ensino
 * @dev Contrato para gerenciamento de identidades e recompensas tokenizadas.
 * ============================================================================
 * CONCEITOS FUNDAMENTAIS DE BLOCKCHAIN APLICADOS NESTE CONTRATO:
 * ============================================================================
 * * 1. O que é Gas?
 * Gas é a unidade de medida do esforço computacional necessário para executar
 * operações na rede Ethereum. Funções que alteram dados (como registrarUsuario)
 * consomem Gas pago pelo remetente. Funções de leitura (como consultarUsuario)
 * são gratuitas.
 * * 2. Como funciona a EVM (Ethereum Virtual Machine)?
 * A EVM é o ambiente de execução isolado onde este contrato roda. Ela garante
 * que o código seja executado exatamente da mesma forma em todos os nós da
 * rede global, garantindo o consenso descentralizado sem depender de um
 * servidor central.
 * * 3. Diferença para Contratos Tradicionais:
 * Enquanto um contrato tradicional depende de advogados e do sistema judiciário
 * para garantir seu cumprimento, um Smart Contract é autoexecutável. A regra
 * "O código é a lei" significa que as lógicas matemáticas aqui descritas são
 * imutáveis e impossíveis de serem fraudadas ou ignoradas pelas partes.
 * ============================================================================
 * CASO DE USO REAL: SISTEMA DE RECOMPENÇAS PARA INSTITUIÇÕES DE ENSINO
 * ============================================================================
 * Este contrato pode atuar como o motor principal de um sistema de incentivo
 * (gamificação) para atividades de estudantes em um campus universitário.
 * Exemplo: Alunos do campus se registram no sistema associando suas identidades
 * a uma carteira digital (registrarUsuario). Professores podem recompensar esses
 * alunos (recompensarUsuario) por entregarem projetos de pesquisa ou participarem
 * de eventos. Os saldos acumulados (saldos) são transparentes, imutáveis e podem
 * ser posteriormente trocados por benefícios ou créditos extras, sem risco de
 * manipulação de dados em bancos centralizados.
 */

contract RegistroUsuariosRecompensa {
    // Estrutura para armazenar informações do usuário
    struct Usuario {
        string nome;
        bool registrado; // Indica se o usuário está registrado, para evitar registros duplicados
    }

    // Estrutura para retornar detalhes do usuário, incluindo o endereço da carteira, nome e saldo de recompensas
    struct DetalheUsuario {
        address carteira;
        string nome;
        uint256 saldo;
    }

    // Mapeamento para armazenar os usuários registrados, associando o endereço do usuário à sua estrutura de dados
    mapping(address => Usuario) private usuarios;

    // Mapeamento para armazenar os saldos de recompensas dos usuários, associando o endereço do usuário ao seu saldo
    mapping(address => uint256) private saldos;

    // Array para armazenar os endereços dos usuários registrados, visando a iteração e consulta de todos os usuários
    address[] private enderecosUsuarios;

    address public admin; // Endereço do administrador do contrato, que tem permissão para atribuir recompensas

    event UsuarioRegistrado(address indexed usuario, string nome); // Evento para notificar quando um usuário é registrado
    event RecompensaAtribuida(address indexed usuario, uint256 valor); // Evento para notificar quando uma recompensa é atribuída a um usuário

    // Construtor do contrato, que é executado apenas uma vez quando o contrato é implantado
    constructor() {
        admin = msg.sender; // Define o criador do contrato como administrador
    }

    modifier somenteAdmin() {
        require(
            msg.sender == admin,
            unicode"Apenas o administrador pode executar esta ação."
        ); // Verifica se quem está chamando a função é o administrador
        _;
    }

    // Função para registrar um novo usuário, que recebe o nome do usuário como parâmetro
    function registrarUsuario(string memory _nome) public {
        require(
            bytes(_nome).length > 0,
            unicode"O nome do usuário não pode ser vazio."
        ); // Verifica se o nome do usuário não é vazio
        require(
            bytes(_nome).length <= 100,
            unicode"O nome do usuário não pode exceder 100 caracteres."
        ); // Verifica se o nome do usuário não excede 100 caracteres
        require(
            !usuarios[msg.sender].registrado,
            unicode"Usuário já registrado."
        ); // Verifica se o usuário já está registrado

        usuarios[msg.sender] = Usuario(_nome, true); // Armazena as informações do usuário no mapeamento

        saldos[msg.sender] = 0; // Inicializa o saldo de recompensas do usuário como zero

        enderecosUsuarios.push(msg.sender); // Adiciona o endereço do usuário ao array de endereços

        emit UsuarioRegistrado(msg.sender, _nome); // Emite um evento para notificar que um usuário foi registrado
    }

    // Função para atribuir recompensas a um usuário, que recebe o endereço do usuário e o valor da recompensa como parâmetros
    function recompensarUsuario(
        address _carteira,
        uint256 _valor
    ) public somenteAdmin {
        require(
            usuarios[_carteira].registrado,
            unicode"Usuário não registrado."
        ); // Verifica se o usuário para quem a recompensa será atribuída está registrado

        saldos[_carteira] += _valor; // Incrementa o saldo de recompensas do usuário em 10 tokens simulados

        emit RecompensaAtribuida(_carteira, _valor); // Emite um evento para notificar que uma recompensa foi atribuída a um usuário
    }

    // Função para consultar as informações de um usuário, que recebe o endereço do usuário como parâmetro e retorna o endereço, nome e saldo de recompensas do usuário
    // O modificador "view" indica que esta função não altera o estado do contrato e pode ser chamada sem custo de gás
    function consultarUsuario(
        address _carteira
    ) public view returns (address, string memory, uint256) {
        // Verifica se quem está chamando a função é o administrador ou o próprio usuário
        require(
            msg.sender == admin || msg.sender == _carteira,
            unicode"Apenas o administrador ou o próprio usuário podem consultar as informações."
        );

        return (_carteira, usuarios[_carteira].nome, saldos[_carteira]);
    }

    // Função para listar todos os usuários registrados, que retorna um array de estruturas DetalheUsuario contendo o endereço, nome e saldo de recompensas de cada usuário
    function listarUsuarios()
        public
        view
        somenteAdmin
        returns (DetalheUsuario[] memory)
    {
        // Cria um array de DetalheUsuario com o mesmo tamanho do array de endereços de usuários registrados
        DetalheUsuario[] memory detalhes = new DetalheUsuario[](
            enderecosUsuarios.length
        );

        // Itera sobre o array de endereços de usuários registrados e preenche o array de detalhes com as informações de cada usuário
        for (uint256 i = 0; i < enderecosUsuarios.length; i++) {
            address usuario = enderecosUsuarios[i];
            detalhes[i] = DetalheUsuario({
                carteira: usuario,
                nome: usuarios[usuario].nome,
                saldo: saldos[usuario]
            });
        }
        return detalhes;
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

contract RegistroUsuariosRecompensa {
    
    // Estrutura para armazenar informações do usuário
    struct Usuario {
        string nome;
        bool registrado; // Indica se o usuário está registrado, para evitar registros duplicados
    }
    
    // Mapeamento para armazenar os usuários registrados, associando o endereço do usuário à sua estrutura de dados
    mapping (address => Usuario) private usuarios;
    
    // Mapeamento para armazenar os saldos de recompensas dos usuários, associando o endereço do usuário ao seu saldo
    mapping (address => uint256) private saldos;
    
    address public admin; // Endereço do administrador do contrato, que tem permissão para atribuir recompensas

    event UsuarioRegistrado(address indexed usuario, string nome); // Evento para notificar quando um usuário é registrado
    event RecompensaAtribuida(address indexed usuario, uint256 valor); // Evento para notificar quando uma recompensa é atribuída a um usuário

    // Construtor do contrato, que é executado apenas uma vez quando o contrato é implantado
    constructor() {
        admin = msg.sender; // Define o criador do contrato como administrador
    }

    modifier somenteAdmin {
        require(msg.sender == admin, "Apenas o administrador pode atribuir recompensas."); // Verifica se quem está chamando a função é o administrador
        _;
    }

    // Função para registrar um novo usuário, que recebe o nome do usuário como parâmetro
    function registrarUsuario(string memory _nome) public {
        require(bytes(_nome).length > 0, "O nome do usuario nao pode ser vazio."); // Verifica se o nome do usuário não é vazio
        require(!usuarios[msg.sender].registrado, "Usuario ja registrado."); // Verifica se o usuário já está registrado

        usuarios[msg.sender] = Usuario(_nome, true); // Armazena as informações do usuário no mapeamento

        saldos[msg.sender] = 0; // Inicializa o saldo de recompensas do usuário como zero

        emit UsuarioRegistrado(msg.sender, _nome); // Emite um evento para notificar que um usuário foi registrado
    }

    // Função para atribuir recompensas a um usuário, que recebe o endereço do usuário e o valor da recompensa como parâmetros
    function recompensarUsuario(address _carteira, uint256 _valor) public somenteAdmin {
        require(usuarios[_carteira].registrado, "Usuario nao registrado."); // Verifica se o usuário para quem a recompensa será atribuída está registrado

        saldos[_carteira] += _valor; // Incrementa o saldo de recompensas do usuário em 10 tokens simulados

        emit RecompensaAtribuida(_carteira, _valor); // Emite um evento para notificar que uma recompensa foi atribuída a um usuário
    }

    // Função para consultar as informações de um usuário, que recebe o endereço do usuário como parâmetro e retorna o endereço, nome e saldo de recompensas do usuário
    // O modificador "view" indica que esta função não altera o estado do contrato e pode ser chamada sem custo de gás
    function consultarUsuario(address _carteira) public view returns (address, string memory, uint256) {
        // Verifica se quem está chamando a função é o administrador ou o próprio usuário
        require(msg.sender == admin || msg.sender == _carteira, "Apenas o administrador ou o proprio usuario podem consultar as informacoes.");

        return (_carteira, usuarios[_carteira].nome, saldos[_carteira]);
    }

}
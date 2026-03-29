import assert from "node:assert/strict";
import { beforeEach, describe, it } from "node:test";
import hre from "hardhat";

describe("Testes de Integracao simulando carteiras MetaMask", () => {
  let viem;
  let publicClient;
  let adminWallet;
  let aliceWallet;
  let bobWallet;
  let terceiroWallet;
  let contratoAddress;

  async function contratoComo(walletClient) {
    return viem.getContractAt("RegistroUsuariosRecompensa", contratoAddress, {
      client: {
        public: publicClient,
        wallet: walletClient,
      },
    });
  }

  beforeEach(async () => {
    ({ viem } = await hre.network.connect());

    publicClient = await viem.getPublicClient();
    [adminWallet, aliceWallet, bobWallet, terceiroWallet] =
      await viem.getWalletClients();

    const contrato = await viem.deployContract("RegistroUsuariosRecompensa", [], {
      client: {
        public: publicClient,
        wallet: adminWallet,
      },
    });

    contratoAddress = contrato.address;
  });

  it("define o deployer como admin no construtor", async () => {
    const contratoAdmin = await contratoComo(adminWallet);

    const adminOnChain = await contratoAdmin.read.admin();

    assert.equal(adminOnChain.toLowerCase(), adminWallet.account.address.toLowerCase());
  });

  it("permite registrarUsuario usando uma carteira conectada", async () => {
    const contratoAlice = await contratoComo(aliceWallet);

    const txHash = await contratoAlice.write.registrarUsuario(["Alice"]);
    await publicClient.waitForTransactionReceipt({ hash: txHash });

    const [carteira, nome, saldo] = await contratoAlice.read.consultarUsuario(
      [aliceWallet.account.address],
      { account: aliceWallet.account.address }
    );

    assert.equal(carteira.toLowerCase(), aliceWallet.account.address.toLowerCase());
    assert.equal(nome, "Alice");
    assert.equal(saldo, 0n);
  });

  it("reverte registrarUsuario para nome vazio, nome muito longo e cadastro duplicado", async () => {
    const contratoAlice = await contratoComo(aliceWallet);

    await assert.rejects(
      () => contratoAlice.write.registrarUsuario([""]),
      /nome do usuário não pode ser vazio/i
    );

    const nomeMuitoLongo = "a".repeat(101);
    await assert.rejects(
      () => contratoAlice.write.registrarUsuario([nomeMuitoLongo]),
      /não pode exceder 100 caracteres/i
    );

    await contratoAlice.write.registrarUsuario(["Alice"]);

    await assert.rejects(
      () => contratoAlice.write.registrarUsuario(["Alice"]),
      /usuário já registrado/i
    );
  });

  it("permite recompensarUsuario quando a carteira admin envia a transacao", async () => {
    const contratoAdmin = await contratoComo(adminWallet);
    const contratoAlice = await contratoComo(aliceWallet);

    await contratoAlice.write.registrarUsuario(["Alice"]);
    await contratoAdmin.write.recompensarUsuario([aliceWallet.account.address, 50n]);

    const [, , saldo] = await contratoAlice.read.consultarUsuario(
      [aliceWallet.account.address],
      { account: aliceWallet.account.address }
    );

    assert.equal(saldo, 50n);
  });

  it("reverte recompensarUsuario para carteira nao-admin e para usuario nao registrado", async () => {
    const contratoAlice = await contratoComo(aliceWallet);
    const contratoAdmin = await contratoComo(adminWallet);

    await assert.rejects(
      () => contratoAlice.write.recompensarUsuario([aliceWallet.account.address, 10n]),
      /apenas o administrador/i
    );

    await assert.rejects(
      () => contratoAdmin.write.recompensarUsuario([bobWallet.account.address, 10n]),
      /usuário não registrado/i
    );
  });

  it("permite consultarUsuario para o proprio usuario e para o admin", async () => {
    const contratoAdmin = await contratoComo(adminWallet);
    const contratoAlice = await contratoComo(aliceWallet);

    await contratoAlice.write.registrarUsuario(["Alice"]);
    await contratoAdmin.write.recompensarUsuario([aliceWallet.account.address, 25n]);

    const dadosPeloUsuario = await contratoAlice.read.consultarUsuario(
      [aliceWallet.account.address],
      { account: aliceWallet.account.address }
    );

    const dadosPeloAdmin = await contratoAdmin.read.consultarUsuario(
      [aliceWallet.account.address],
      { account: adminWallet.account.address }
    );

    assert.equal(dadosPeloUsuario[1], "Alice");
    assert.equal(dadosPeloUsuario[2], 25n);
    assert.equal(dadosPeloAdmin[1], "Alice");
    assert.equal(dadosPeloAdmin[2], 25n);
  });

  it("reverte consultarUsuario quando um terceiro tenta ler dados de outra carteira", async () => {
    const contratoAlice = await contratoComo(aliceWallet);
    const contratoTerceiro = await contratoComo(terceiroWallet);

    await contratoAlice.write.registrarUsuario(["Alice"]);

    await assert.rejects(
      () =>
        contratoTerceiro.read.consultarUsuario([aliceWallet.account.address], {
          account: terceiroWallet.account.address,
        }),
      /apenas o administrador ou o próprio usuário/i
    );
  });

  it("permite listarUsuarios para admin e reverte para nao-admin", async () => {
    const contratoAdmin = await contratoComo(adminWallet);
    const contratoAlice = await contratoComo(aliceWallet);
    const contratoBob = await contratoComo(bobWallet);

    await contratoAlice.write.registrarUsuario(["Alice"]);
    await contratoBob.write.registrarUsuario(["Bob"]);
    await contratoAdmin.write.recompensarUsuario([aliceWallet.account.address, 15n]);

    const lista = await contratoAdmin.read.listarUsuarios({
      account: adminWallet.account.address,
    });

    assert.equal(lista.length, 2);
    assert.equal(lista[0].nome, "Alice");
    assert.equal(lista[0].saldo, 15n);
    assert.equal(lista[1].nome, "Bob");
    assert.equal(lista[1].saldo, 0n);

    await assert.rejects(
      () =>
        contratoAlice.read.listarUsuarios({
          account: aliceWallet.account.address,
        }),
      /apenas o administrador/i
    );
  });
});

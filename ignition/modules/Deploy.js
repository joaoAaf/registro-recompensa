import { buildModule } from "@nomicfoundation/hardhat-ignition/modules"

export default buildModule("Deploy", modules => {
    const deploy = modules.contract("RegistroUsuariosRecompensa")
    return { deploy }
})
# rtl8188fu-zen (Linux Kernel 6.x / 7.x+ & Arch Linux / Zen)

Fork atualizado e pré-configurado do driver Wi-Fi USB **Realtek RTL8188FU** (`0bda:f179`), corrigido para compilar e operar com estabilidade em kernels Linux modernos (testado no **Arch Linux `7.3.4-zen2-2-zen`**) com suporte completo a **DKMS**.

> **Nota sobre compatibilidade:** Embora o módulo `rtl8xxxu` tenha sido adicionado ao kernel principal a partir da versão 6.2, alguns adaptadores USB baseados no chipset **RTL8188FU** apresentam quedas de conexão, falhas de autenticação WPA/WPA2 ou baixa taxa de transferência com o driver genérico. Este repositório resolve esses problemas com patches no código-fonte e configurações otimizadas prontas para uso.

---

## Principais Melhorias deste Fork

- **Compatibilidade com Kernels Modernos (6.x / 7.x+):** Ajustes nas APIs internas do kernel (`cfg80211`, `ioctl`, `os_intfs`, `rtw_br_ext` e `phydm`) para compilação limpa sem erros.
- **Estabilidade de Conexão e USB (`modprobe.d`):** Desativação do modo de economia de energia agressivo e agregação RX USB (`rtw_ips_mode=0`, `rtw_usb_rxagg_mode=0`) para eliminar desconexões aleatórias.
- **Compatibilidade com `wpa_supplicant`:** Drop-in do systemd (`-D nl80211,wext`) incluído para evitar falhas de associação com NetworkManager e wpa_supplicant recentes.
- **Instalação Automatizada via DKMS:** Script `install-setup.sh` que registra o módulo no DKMS (recompilando automaticamente a cada atualização de kernel) e aplica todas as configurações em `/etc/`.

---

## Dicas de Hardware e Reconhecimento USB

Durante a validação prática deste driver, alguns comportamentos físicos da interface USB se mostraram essenciais para uma instalação sem falhas:

- **Use uma porta USB 2.0 traseira (direto na placa-mãe):** Os testes e a homologação foram realizados com o adaptador conectado diretamente a uma porta **USB 2.0** no painel traseiro da placa-mãe. Portas frontais do gabinete ou hubs USB externos frequentemente sofrem quedas de tensão ou interferência eletromagnética que causam desconexões no chipset RTL8188FU.
- **Reconecte o adaptador após instalar o módulo (Unplug / Replug):** Após rodar o `install-setup.sh` e carregar o módulo `rtl8188fu` pela primeira vez, **remova fisicamente o adaptador USB e conecte-o novamente** na porta. Isso força o subsistema USB do kernel Linux e o `udev` a reenumerarem o barramento físico, desvincularem eventuais drivers genéricos anteriores e criarem a interface sem fio (`wlan0` / `wlp...`) limpa com os novos parâmetros de energia.

---

## Instalação Rápida (Recomendada)

### 1. Instale os pré-requisitos (headers do kernel, compilador e DKMS)

**Arch Linux / Manjaro / EndeavourOS (Kernel Zen):**

```bash
sudo pacman -S --needed base-devel linux-zen-headers dkms git
```

(Se usar o kernel padrão do Arch, substitua linux-zen-headers por linux-headers.)

Debian / Ubuntu / Mint / Pop!_OS:

```bash
sudo apt update && sudo apt install -y build-essential git dkms linux-headers-$(uname -r)
```

2. Clone o repositório e execute o instalador automatizado:

```bash
git clone https://github.com/evilasio-david/rtl8188fu-zen.git
cd rtl8188fu-zen
chmod +x install-setup.sh
./install-setup.sh
```
* Secure Boot: Se o Secure Boot estiver ativado na sua BIOS/UEFI, certifique-se de que sua chave local MOK do DKMS (/var/lib/dkms/mok.pub) esteja importada para que o kernel carregue o módulo assinado.

O que o install-setup.sh faz automaticamente?

1) Copia config/modprobe.d/rtl8188fu.conf para /etc/modprobe.d/rtl8188fu.conf.

2) Copia config/wpa_supplicant.service.d/override.conf para /etc/systemd/system/wpa_supplicant.service.d/override.conf.

3) Registra e compila o módulo via DKMS (dkms add / dkms autoinstall).

4) Atualiza o mapa de dependências (depmod -a) e reinicia wpa_supplicant e NetworkManager.

* (Opcional) Se o módulo nativo rtl8xxxu estiver em conflito no seu sistema, você pode colocá-lo em blacklist:

```bash
echo 'blacklist rtl8xxxu' | sudo tee /etc/modprobe.d/rtl8xxxu-blacklist.conf
```

Como Desinstalar:

```bash
sudo dkms remove rtl8188fu/1.0 --all
sudo rm -f /etc/modprobe.d/rtl8188fu.conf /etc/modprobe.d/rtl8xxxu-blacklist.conf
sudo rm -rf /etc/systemd/system/wpa_supplicant.service.d/override.conf
sudo systemctl daemon-reload
sudo depmod -a
```

Créditos
Baseado no trabalho original de kelebek333/rtl8188fu, atualizado e empacotado para kernels recentes por Evilásio David.

```bash
*Verificação:* Após rodar o comando, abra `https://github.com/evilasio-david/rtl8188fu-zen` e confira se cada seção aparece apenas uma vez e se os links apontam direto para os URLs do GitHub.
```

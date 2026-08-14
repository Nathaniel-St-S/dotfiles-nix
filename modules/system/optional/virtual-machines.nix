_: {
  flake.modules.virtualMachines.system =
    {
      config,
      lib,
      pkgs,
      ...
    }:

    let
      username = config.my.username;
      isoDir = "/data/${username}/VirtualMachines/Isos";

      ovmfSecureBoot = pkgs.OVMF.override {
        secureBoot = true;
        tpmSupport = true;
      };

      mkVmXml =
        {
          name,
          iso,
          macAddress,
          uuid,
          tpm ? false,
          secureBoot ? false,
          extraCdrom ? null,
        }:
        let
          loaderPkg = if secureBoot then ovmfSecureBoot else pkgs.OVMF;
        in
        pkgs.writeText "${name}.xml" ''
          <domain type='kvm'>
            <name>${name}</name>
            <uuid>${uuid}</uuid>
            <memory unit='GiB'>8</memory>
            <currentMemory unit='GiB'>8</currentMemory>
            <vcpu placement='static'>2</vcpu>
            <os>
              <type arch='x86_64' machine='q35'>hvm</type>
              <loader readonly='yes' type='pflash'>${loaderPkg.fd}/FV/OVMF_CODE.fd</loader>
              <nvram template='${loaderPkg.fd}/FV/OVMF_VARS.fd'>/var/lib/libvirt/qemu/nvram/${name}_VARS.fd</nvram>
              <boot dev='hd'/>
              <boot dev='cdrom'/>
            </os>
            <features>
              <acpi/>
              <apic/>
              ${lib.optionalString secureBoot "<smm state='on'/>"}
            </features>
            <cpu mode='host-passthrough' check='none'/>
            <clock offset='utc'/>
            <on_poweroff>destroy</on_poweroff>
            <on_reboot>restart</on_reboot>
            <on_crash>destroy</on_crash>
            <devices>
              <disk type='file' device='disk'>
                <driver name='qemu' type='qcow2'/>
                <source file='/var/lib/libvirt/images/${name}.qcow2'/>
                <target dev='vda' bus='virtio'/>
              </disk>
              <disk type='file' device='cdrom'>
                <driver name='qemu' type='raw'/>
                <source file='${iso}'/>
                <target dev='sda' bus='sata'/>
                <readonly/>
              </disk>
              ${lib.optionalString (extraCdrom != null) ''
                <disk type='file' device='cdrom'>
                  <driver name='qemu' type='raw'/>
                  <source file='${extraCdrom}'/>
                  <target dev='sdb' bus='sata'/>
                  <readonly/>
                </disk>
              ''}
              <interface type='network'>
                <source network='default'/>
                <mac address='${macAddress}'/>
                <model type='virtio'/>
              </interface>
              <graphics type='spice' autoport='yes'/>
              <video>
                <model type='qxl'/>
              </video>
              <channel type='spicevmc'>
                <target type='virtio' name='com.redhat.spice.0'/>
              </channel>
              ${lib.optionalString tpm ''
                <tpm model='tpm-crb'>
                  <backend type='emulator' version='2.0'/>
                </tpm>
              ''}
            </devices>
          </domain>
        '';

      defaultNetworkXml = pkgs.writeText "default-network.xml" ''
        <network>
          <name>default</name>
          <uuid>c1a1e6d2-1f34-4b8a-9e21-7a1f6b9d0000</uuid>
          <forward mode='nat'/>
          <bridge name='virbr0' stp='on' delay='0'/>
          <ip address='192.168.122.1' netmask='255.255.255.0'>
            <dhcp>
              <range start='192.168.122.2' end='192.168.122.254'/>
            </dhcp>
          </ip>
        </network>
      '';

      vms = [
        {
          name = "fedora-workstation";
          iso = "${isoDir}/Fedora-Workstation-Live-44-1.7.x86_64.iso";
          macAddress = "52:54:00:aa:bb:01";
          uuid = "c1a1e6d2-1f34-4b8a-9e21-7a1f6b9d0011";
        }
        {
          name = "win11";
          iso = "${isoDir}/Win11_25H2_English_x64_v2.iso";
          macAddress = "52:54:00:aa:bb:02";
          uuid = "c1a1e6d2-1f34-4b8a-9e21-7a1f6b9d0022";
          tpm = true;
          secureBoot = true;
          extraCdrom = "${isoDir}/virtio-win.iso";
        }
        {
          name = "archlinux";
          iso = "${isoDir}/archlinux-2026.08.01-x86_64.iso";
          macAddress = "52:54:00:aa:bb:03";
          uuid = "c1a1e6d2-1f34-4b8a-9e21-7a1f6b9d0033";
        }
        {
          name = "linuxmint";
          iso = "${isoDir}/linuxmint-22.3-cinnamon-64bit.iso";
          macAddress = "52:54:00:aa:bb:04";
          uuid = "c1a1e6d2-1f34-4b8a-9e21-7a1f6b9d0044";
        }
      ];
    in
    {
      virtualisation.libvirtd = {
        enable = true;
        qemu = {
          runAsRoot = true;
          package = pkgs.qemu_kvm;
          swtpm.enable = true;
        };
      };

      virtualisation.spiceUSBRedirection.enable = true;
      programs.virt-manager.enable = true;
      networking.firewall.trustedInterfaces = [ "virbr0" ];

      users.users.${username}.extraGroups = [
        "libvirtd"
        "kvm"
      ];

      my.persistence.directories = [
        "/etc/libvirt"
        "/var/lib/libvirt"
      ];

      environment.systemPackages = with pkgs; [
        (pkgs.writeShellScriptBin "libvirt-declare-vms" (
          ''
            set -euo pipefail
            mkdir -p /var/lib/libvirt/images
            ${pkgs.libvirt}/bin/virsh net-define ${defaultNetworkXml} 2>/dev/null || true
            ${pkgs.libvirt}/bin/virsh net-start default 2>/dev/null || true
            ${pkgs.libvirt}/bin/virsh net-autostart default 2>/dev/null || true
          ''
          + lib.concatMapStringsSep "\n" (vm: ''
            if [ ! -f /var/lib/libvirt/images/${vm.name}.qcow2 ]; then
              ${pkgs.qemu_kvm}/bin/qemu-img create -f qcow2 /var/lib/libvirt/images/${vm.name}.qcow2 60G
            fi
            ${pkgs.libvirt}/bin/virsh define ${mkVmXml vm}
          '') vms
        ))

        swtpm
        virt-viewer
      ];
    };
}

from test_driver.machine import BaseMachine


start_all()

all_machines = [dns, outsider, service, spoke, vpsfree]

vpsfree_ip = "192.168.1.5"

def wait_for_services(machine: BaseMachine, services: list[str]):
    for s in services:
        machine.wait_for_unit(f"{s}.service")

def services_starting_test():
    vpsfree_services = ["matrix-synapse",
                        "mautrix-telegram",
                        "mautrix-whatsapp",
                        "matrix-appservice-irc",
                        "ntfy-sh",
                        "livekit",
                        "dnscrypt-proxy",
                        "unbound",
                        "nginx",
                        "dovecot"
                        ]
    dns_services = ["unbound"]
    wait_for_services(vpsfree, vpsfree_services)
    wait_for_services(dns, dns_services)

def wireguard_test():
    spoke.succeed("ip a show wg0 | rg UP")
    vpsfree.succeed("ip a show wg0 | rg UP")
    vpsfree.succeed("ping -c1 10.0.0.2")
    spoke.succeed("ping -c1 10.0.0.1")
    outsider.succeed("curl service")
    spoke.succeed(f"curl service | rg {vpsfree_ip}")


def sops_test():
    vpsfree.succeed("ls -al /run/secrets-for-users")
    vpsfree.succeed("ls -al /run/secrets")

def nginx_test():
    outsider.succeed("curl https://idimitrov.dev | rg 'posts about software'")
    spoke.succeed("curl https://push.idimitrov.dev | rg 'ntfy web'")
    outsider.fail("curl https://push.idimitrov.dev | rg 'ntfy web'")
    spoke.succeed("curl https://dav.idimitrov.dev | rg 'Redirected to /.web'")
    outsider.fail("curl https://dav.idimitrov.dev | rg 'Redirected to /.web'")
    spoke.succeed("curl https://synapse-admin.idimitrov.dev | rg 'Synapse-Admin'")
    outsider.fail("curl https://synapse-admin.idimitrov.dev | rg 'Synapse-Admin'")

# Order the test execution
sops_test()
wireguard_test()
services_starting_test()
nginx_test()

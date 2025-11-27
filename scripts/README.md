## Script Ansible
### Deverá estar dentro de uma maquina Linux e executar o playbook

Ter gcloud instalado e ansible
fazer gcloud init para configs e entrar..vai abrir no browser

Deverá ser mudado o project_id dentro do ficheiro yml.
Para saber o project_id gcloud projects list

```bash
ansible-playbook vm_com_imagem.yml
```
Para conectar à máquina:

Mudar o project name no proximo comando.

```bash
gcloud compute ssh --zone "us-west1-b" "projeto-abd" --project "meiuni"
```
Ou configurar chave à partida no Ansible

fazer cd ..
depois cd/projetoABD/group-4

Codigo atual está lá

DBNAME=projetoabd
USER=projetoabd
PASSWORD=123456789

Para ligar-se ao psql da db
psql -h localhost -U projetoabd -d projetoabd

## NAO ESQUECER DE DESTROY DA MAQUINA

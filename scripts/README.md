## Script Ansible
### Deverá estar dentro de uma maquina Linux e executar o playbook
```bash
ansible-playbook create_vm.yml
```
Ter gcloud instalado e ansible
fazer gcloud init para configs
Deverá ser mudado o project_id dentro do ficheiro yml.
Para saber o project_id gcloud projects list
Para conectar à máquina:

```bash
gcloud compute ssh projeto-abd --zone=us-west1-b
```
Ou configurar chave à partida no Ansible

DBNAME=projetoabd
USER=projetoabd
PASSWORD=projetoabd
Para ligar-se ao psql da db
psql -h localhost -U projetoabd -d projetoabd
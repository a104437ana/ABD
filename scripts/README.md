## Script Ansible
### Deverá estar dentro de uma maquina Linux e executar o playbook

Ter gcloud instalado e ansible
fazer gcloud init para configs e entrar..vai abrir no browser

Ter aceitado invite para entrar no projeto primerio

```bash
ansible-playbook vm_com_imagem.yml
```
Para conectar à máquina:

Mudar o project name no proximo comando.

```bash
gcloud compute ssh --zone "us-west1-b" "projeto-abd" --project "meiuni"
```
Ou configurar chave à partida no Ansible

```bash
gcloud compute ssh --zone "us-west1-b" "projeto-abd" --project "meiuni"
```

fazer cd ..
depois cd/projetoABD/group-4

Codigo atual está lá

DBNAME=projetoabd
USER=projetoabd
PASSWORD=123456789

Para ligar-se ao psql da db
psql -h localhost -U projetoabd -d projetoabd

### Testar exemplo

java -jar target/transactional-1.0-SNAPSHOT.jar -d jdbc:postgresql://localhost:5432/projetoabd -U projetoabd -P 123456789 -W 15 -R 180 -c 16

## NAO ESQUECER DE DESTROY DA MAQUINA
gcloud compute instances delete "projeto-abd" --zone="us-west1-b"

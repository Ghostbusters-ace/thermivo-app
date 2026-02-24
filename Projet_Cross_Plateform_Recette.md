# Cahier de Recette - Application Thermivo

---

## Bilan de la Recette

| | Statut |
| :--- | :--- |
| **Version :** | 1.0 |
| **Environnement :** | Android / iOS |
| **Langage :** | Flutter |
| **Résultat d'ensemble :** | Échec partiel |
| **Bloquant :** | 1 |
| **Non bloquant :** | 2 |
| **Validation :** | Recette terminée |

## Plan de Test

### 1. Authentification

| Scénario | Résultat attendu | Résultat obtenu | Remarques | Statut | Priorité |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **AUTH-01 :** Connexion avec des identifiants valides. | L'utilisateur est connecté et redirigé vers l'écran listant ses bâtiments. | Conforme | RAS | **OK** | **Haute** |
| **AUTH-02 :** Connexion avec un mot de passe erroné. | Un message d'erreur clair est affiché. L'utilisateur reste sur la page de connexion. | Conforme, le message "Email ou mot de passe incorrect" est bien affiché. | RAS | **OK** | **Haute** |
| **AUTH-03 :** Connexion avec un email inconnu. | Un message d'erreur clair est affiché. | Non testé. | | | **Moyenne** |
| **AUTH-04 :** Déconnexion depuis le profil. | L'utilisateur est redirigé vers l'écran de connexion. | Conforme | RAS | **OK** | **Haute** |
| **AUTH-05 :** Création d'un nouveau compte. | L'utilisateur peut créer un compte qui est ensuite utilisable pour la connexion. | Conforme | RAS | **OK** | **Haute** |
| **AUTH-06 :** Tentative de connexion avec des champs vides. | Un message d'erreur clair en français est affiché pour chaque champ manquant. | Conforme, le message "Veuillez remplir ce champ" apparaît. | RAS | **OK** | **Moyenne** |


### 2. UI - UX (Navigation et Affichage)

| Scénario | Résultat attendu | Résultat obtenu | Remarques | Statut | Priorité |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **UI-01 :** Affichage de la liste des bâtiments après connexion. | La liste des bâtiments de l'utilisateur connecté s'affiche. Si la liste est vide, un message l'indique. | Conforme, la liste des bâtiments s'affiche. | RAS | **OK** | **Haute** |
| **UI-02 :** Navigation vers la liste des pièces. | Au clic sur un bâtiment, l'écran affiche la liste des pièces de ce bâtiment. | Conforme, l'application navigue bien vers l'écran des pièces. | RAS | **OK** | **Haute** |
| **UI-03 :** Affichage de la température en temps réel dans la liste des pièces. | Chaque pièce de la liste affiche son nom et la dernière température connue. | Conforme, la température est bien affichée et se met à jour. | RAS | **OK** | **Haute** |
| **UI-04 :** Retour visuel (couleur) de la température. | La couleur de fond de la carte d'une pièce change en fonction de la température (bleu = froid, rouge = chaud). | Le retour visuel est implémenté via une icône qui change de couleur, et non le fond de la carte. | La fonctionnalité est présente mais l'implémentation diffère légèrement de la spécification. À valider si acceptable. | **OK** | **Moyenne** |
| **UI-05 :** Navigation vers l'écran de pilotage d'une pièce. | Au clic sur une pièce, l'écran de pilotage détaillé de cette pièce s'affiche. | L'application ne navigue pas vers un nouvel écran. La gestion de la température se fait directement sur l'écran de liste des pièces. | Le parcours utilisateur est différent de ce qui était prévu. | **KO** | **Haute** |

### 3. Objet Connecté (Pilotage)

| Scénario | Résultat attendu | Résultat obtenu | Remarques | Statut | Priorité |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **OC-01 :** Modification de la consigne de température. | L'utilisateur peut faire glisser le slider de température. Une commande MQTT est envoyée après un court délai (debounce). | Conforme. Le slider permet de choisir la température et la commande est bien envoyée. | RAS | **OK** | **Haute** |
| **OC-02 :** Modification du niveau de ventilation. | L'utilisateur peut faire glisser le slider de ventilation. Une commande MQTT est envoyée. | La fonctionnalité n'est pas implémentée dans cette version. | Fonctionnalité non prévue pour la v1.0. | **N/A** | **Haute** |
| **OC-03 :** Mise à jour de l'affichage après réception d'un message MQTT. | Lorsque l'équipement confirme un nouvel état de température, la valeur affichée à l'écran est mise à jour. | Conforme. Après modification, la nouvelle température s'affiche et l'icône change bien de couleur. | RAS | **OK** | **Haute** |

### 4. Sécurité

| Scénario | Résultat attendu | Résultat obtenu | Remarques | Statut | Priorité |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **SEC-01 :** Un utilisateur ne voit que ses propres bâtiments. | Un utilisateur A ne peut en aucun cas voir ou accéder aux bâtiments et pièces créés par un utilisateur B. | Conforme. | Vérifié par la mise en place des politiques de sécurité (RLS) sur Supabase. | **OK** | **Haute** |
| **SEC-02 :** Accès direct à une page interne sans être connecté. | L'utilisateur est systématiquement redirigé vers la page de connexion. | Conforme. | La garde de navigation (`AuthGuard`) fonctionne comme attendu. | **OK** | **Haute** |

### 5. Gestion des Erreurs

| Scénario | Résultat attendu | Résultat obtenu | Remarques | Statut | Priorité |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **ERR-01 :** Lancement de l'application sans connexion Internet. | Un message d'erreur clair est affiché à l'écran de connexion, indiquant le problème de réseau. | L'action de connexion échoue silencieusement. Aucun retour visuel n'est fait à l'utilisateur. | Une erreur est visible dans les logs, mais l'interface ne réagit pas. | **KO** | **Moyenne** |
| **ERR-02 :** Perte de connexion pendant l'utilisation. | Si la connexion est perdue, un indicateur ou un message informe l'utilisateur. Les actions de pilotage échouent avec un message d'erreur clair. | Les actions de pilotage échouent silencieusement. L'utilisateur n'est pas informé de la perte de connexion. | L'utilisateur peut penser que l'action a fonctionné alors que ce n'est pas le cas. | **KO** | **Moyenne** |

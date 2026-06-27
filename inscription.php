<?php
include 'config.php';
include 'session.php';
 
$message = "";
$type = "";
 
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $nom = trim($_POST['nom']);
    $prenom = trim($_POST['prenom']);
    $mail = trim($_POST['mail']);
    $mdp = $_POST['mdp'];
    $mdp2 = $_POST['mdp_confirmation'];
 
    if ($nom === "" || $prenom === "" || $mail === "" || $mdp === "") {
        $message = "Merci de remplir tous les champs."; $type = "erreur";
    } elseif (!filter_var($mail, FILTER_VALIDATE_EMAIL)) {
        $message = "L'adresse email n'est pas valide."; $type = "erreur";
    } elseif ($mdp !== $mdp2) {
        $message = "Les deux mots de passe ne sont pas identiques."; $type = "erreur";
    } elseif (strlen($mdp) < 4) {
        $message = "Le mot de passe doit faire au moins 4 caracteres."; $type = "erreur";
    } else {
        $req = $pdo->prepare("SELECT idu FROM users WHERE mail = ?");
        $req->execute([$mail]);
        if ($req->rowCount() > 0) {
            $message = "Cet email est deja utilise."; $type = "erreur";
        } else {
            $req = $pdo->prepare("INSERT INTO users (nom, prenom, mail, mdp, role, bloque) VALUES (?, ?, ?, ?, 1, 0)");
            $req->execute([$nom, $prenom, $mail, password_hash($mdp, PASSWORD_DEFAULT)]);
            $message = "Compte cree ! Vous pouvez vous connecter."; $type = "succes";
        }
    }
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Inscription - QCM</title>
    <link rel="stylesheet" href="style.css">
</head>
<body class="page-auth">
    <div class="carte">
        <h1>Creer un compte</h1>
 
        <?php if ($message) echo "<div class='msg $type'>" . htmlspecialchars($message) . "</div>"; ?>
 
        <form method="POST">
            <label>Nom</label>
            <input type="text" name="nom" required>
            <label>Prenom</label>
            <input type="text" name="prenom" required>
            <label>Email</label>
            <input type="email" name="mail" required>
            <label>Mot de passe</label>
            <input type="password" name="mdp" required>
            <label>Confirmer le mot de passe</label>
            <input type="password" name="mdp_confirmation" required>
            <button type="submit">S'inscrire</button>
        </form>
 
        <div class="lien-bas">Deja un compte ? <a href="connexion.php">Se connecter</a></div>
    </div>
</body>
</html>

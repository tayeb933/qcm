<?php
include 'config.php';
include 'session.php';
 
if (estConnecte()) { header("Location: index.php"); exit(); }
 
$message = "";
 
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $mail = trim($_POST['mail']);
    $mdp = $_POST['mdp'];
 
    $req = $pdo->prepare("SELECT * FROM users WHERE mail = ?");
    $req->execute([$mail]);
    $u = $req->fetch(PDO::FETCH_ASSOC);
 
    if ($u && password_verify($mdp, $u['mdp'])) {
        if ($u['bloque'] == 1) {
            $message = "Votre compte a ete bloque.";
        } else {
            $_SESSION['idu'] = $u['idu'];
            $_SESSION['nom'] = $u['nom'];
            $_SESSION['prenom'] = $u['prenom'];
            $_SESSION['role'] = $u['role'];
            header("Location: index.php");
            exit();
        }
    } else {
        $message = "Email ou mot de passe incorrect.";
    }
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Connexion - QCM</title>
    <link rel="stylesheet" href="style.css">
</head>
<body class="page-auth">
    <div class="carte">
        <h1>Connexion</h1>
 
        <?php if ($message) echo "<div class='msg erreur'>" . htmlspecialchars($message) . "</div>"; ?>
 
        <form method="POST">
            <label>Email</label>
            <input type="email" name="mail" required>
            <label>Mot de passe</label>
            <input type="password" name="mdp" required>
            <button type="submit">Se connecter</button>
        </form>
 
        <div class="lien-bas">Pas encore de compte ? <a href="inscription.php">S'inscrire</a></div>
    </div>
</body>
</html>

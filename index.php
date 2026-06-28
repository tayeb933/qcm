<?php
include 'config.php';
include 'session.php';
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Accueil - QCM</title>
    <link rel="stylesheet" href="style.css">
    <link rel="stylesheet" href="cssnathan.css">
</head>
<body>

<div class="conteneur">

    <div class="topbar">
        <div class="marque">QCM</div>
        <div class="boite-user">
            <?php if (estConnecte()) { ?>
                <span>Connecte : <?= htmlspecialchars($_SESSION['prenom']) ?></span>
                <?php if (estAdmin()) { ?><a href="admin.php">Administration</a><?php } ?>
                <a href="deconnexion.php">Deconnexion</a>
            <?php } else { ?>
                <a href="connexion.php">Connexion</a>
                <a href="inscription.php">Inscription</a>
            <?php } ?>
        </div>
    </div>

    <div class="nav-liens">
        <a href="index.php" class="actif">Accueil</a>
        <a href="qcm.php">Jouer au QCM</a>
        <a href="historique.php">Historique</a>
    </div>

    <h1>Bienvenue sur le QCM</h1>
    <p>Reponds a 10 questions piochees au hasard et decouvre ta note sur 20.</p>
    <a href="qcm.php">Lancer un QCM</a>

</div>

</body>
</html>
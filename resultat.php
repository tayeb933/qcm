<?php
include 'config.php';
include 'session.php';
obligerConnexion();

$note = $_SESSION['derniere_note'] ?? null;
$bonnes = $_SESSION['dernieres_bonnes'] ?? null;
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Resultat - QCM</title>
    <link rel="stylesheet" href="style.css">
    <link rel="stylesheet" href="cssnathan.css">
</head>
<body>

<div class="conteneur">

    <div class="topbar">
        <div class="marque">QCM</div>
        <div class="boite-user">
            <span>Connecte : <?= htmlspecialchars($_SESSION['prenom']) ?></span>
            <?php if (estAdmin()) { ?><a href="admin.php">Administration</a><?php } ?>
            <a href="deconnexion.php">Deconnexion</a>
        </div>
    </div>

    <div class="nav-liens">
        <a href="index.php">Accueil</a>
        <a href="qcm.php">Jouer</a>
        <a href="historique.php">Historique</a>
    </div>

    <?php if ($note !== null) { ?>
        <div class="carte-note">
            <h1>Ta note : <?= $note ?>/20</h1>
            <p><?= $bonnes ?> bonnes reponses sur 10</p>
            <a href="qcm.php">Refaire un QCM</a>
            <a href="historique.php">Voir mon historique</a>
        </div>
    <?php } else { ?>
        <p>Tu n as pas encore fait de QCM.</p>
        <a href="qcm.php">Lancer un QCM</a>
    <?php } ?>

</div>

</body>
</html>
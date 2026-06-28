<?php
include 'config.php';
include 'session.php';
obligerConnexion();

$req = $pdo->prepare("SELECT * FROM resultats WHERE idu = ? ORDER BY date DESC");
$req->execute([$_SESSION['idu']]);
$tentatives = $req->fetchAll(PDO::FETCH_ASSOC);
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Historique - QCM</title>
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
        <a href="historique.php" class="actif">Historique</a>
    </div>

    <h1>Mon historique</h1>

    <?php if (count($tentatives) > 0) { ?>
    <table class="tableau-historique">
        <tr><th>Date</th><th>Note</th></tr>
        <?php foreach ($tentatives as $t) { ?>
        <tr>
            <td><?= $t['date'] ?></td>
            <td><?= $t['note'] ?>/20</td>
        </tr>
        <?php } ?>
    </table>
    <?php } else { ?>
        <p>Tu n as encore passe aucun QCM.</p>
        <a href="qcm.php">Lancer ton premier QCM</a>
    <?php } ?>

</div>

</body>
</html>
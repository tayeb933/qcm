<?php
include 'config.php';
include 'session.php';
obligerConnexion();

$resultat = $_SESSION['dernier_resultat'] ?? null;
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Resultat - QCM</title>
    <link rel="stylesheet" href="style.css">
    <link rel="stylesheet" href="cssnathan.css">
</head>
<body>

<div class="conteneur">

    <div class="topbar">
        <div class="marque">QCM<span>Master</span></div>
        <div class="boite-user">
            <span class="nom-user">Connecte : <strong><?= htmlspecialchars($_SESSION['prenom']) ?></strong></span>
            <?php if (estAdmin()) { ?><a href="admin.php">Administration</a><?php } ?>
            <a href="deconnexion.php">Deconnexion</a>
        </div>
    </div>

    <div class="nav-liens">
        <a href="index.php">Accueil</a>
        <a href="qcm.php">Jouer au QCM</a>
        <a href="historique.php">Historique</a>
    </div>

    <?php if ($resultat) { ?>

        <div class="carte-note">
            <div class="note-grosse"><?= $resultat['note'] ?>/20</div>
            <p><?= $resultat['bonnes'] ?> bonne(s) reponse(s) sur <?= $resultat['total'] ?></p>
            <a href="qcm.php?nouveau=1" class="bouton-jouer">Refaire un QCM</a>
            <a href="historique.php" class="bouton-secondaire">Voir mon historique</a>
        </div>

        <div class="detail-reponses">
            <?php foreach ($resultat['detail'] as $i => $d) { ?>
            <div class="ligne-detail <?= $d['estBonne'] ? 'ligne-bonne' : 'ligne-mauvaise' ?>">
                <p class="question-detail">Q<?= $i + 1 ?>. <?= htmlspecialchars($d['question']) ?></p>
                <p>Ta reponse : <?= htmlspecialchars($d['choisie']) ?></p>
                <?php if (!$d['estBonne']) { ?>
                <p>Bonne reponse : <?= htmlspecialchars($d['correcte']) ?></p>
                <?php } ?>
            </div>
            <?php } ?>
        </div>

    <?php } else { ?>

        <div class="carte-vide">
            <p>Tu n'as pas encore de resultat a afficher.</p>
            <a href="qcm.php?nouveau=1" class="bouton-jouer">Lancer un QCM</a>
        </div>

    <?php } ?>

</div>

</body>
</html>
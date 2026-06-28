<?php
include 'config.php';
include 'session.php';
obligerConnexion();

$req = $pdo->prepare("SELECT * FROM resultats WHERE idu = ? ORDER BY date DESC");
$req->execute([$_SESSION['idu']]);
$tentatives = $req->fetchAll(PDO::FETCH_ASSOC);

$moyenne = null;
$meilleure = null;
if ($tentatives) {
    $notes = array_column($tentatives, 'note');
    $moyenne = array_sum($notes) / count($notes);
    $meilleure = max($notes);
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Historique - QCM</title>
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
        <a href="historique.php" class="actif">Historique</a>
    </div>

    <h1 class="titre-page">Mon historique</h1>

    <?php if ($tentatives) { ?>

        <div class="cartes-stats">
            <div class="carte-stat"><div class="chiffre"><?= count($tentatives) ?></div><div class="libelle">QCM passes</div></div>
            <div class="carte-stat"><div class="chiffre"><?= number_format($moyenne, 1) ?>/20</div><div class="libelle">Moyenne</div></div>
            <div class="carte-stat"><div class="chiffre"><?= $meilleure ?>/20</div><div class="libelle">Meilleure note</div></div>
        </div>

        <table class="tableau-historique">
            <tr><th>Date</th><th>Note</th></tr>
            <?php foreach ($tentatives as $t) { ?>
            <tr>
                <td><?= date('d/m/Y a H:i', strtotime($t['date'])) ?></td>
                <td><span class="badge-note <?= $t['note'] >= 10 ? 'badge-reussi' : 'badge-rate' ?>"><?= $t['note'] ?>/20</span></td>
            </tr>
            <?php } ?>
        </table>

    <?php } else { ?>

        <div class="carte-vide">
            <p>Tu n'as encore passe aucun QCM.</p>
            <a href="qcm.php?nouveau=1" class="bouton-jouer">Lancer ton premier QCM</a>
        </div>

    <?php } ?>

</div>

</body>
</html>
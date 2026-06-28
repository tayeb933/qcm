<?php
include 'config.php';
include 'session.php';

$nbQuestions  = $pdo->query("SELECT COUNT(*) FROM questions")->fetchColumn();
$nbJoueurs    = $pdo->query("SELECT COUNT(*) FROM users")->fetchColumn();
$nbTentatives = $pdo->query("SELECT COUNT(*) FROM resultats")->fetchColumn();

$moyenneUtilisateur = null;
if (estConnecte()) {
    $req = $pdo->prepare("SELECT AVG(note) AS moyenne FROM resultats WHERE idu = ?");
    $req->execute([$_SESSION['idu']]);
    $moyenneUtilisateur = $req->fetchColumn();
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Accueil - QCM</title>
    <link rel="stylesheet" href="style.css">
    <link rel="stylesheet" href="cssnathan.css">
</head>
<body>

<div class="conteneur">

    <div class="topbar">
        <div class="marque">QCM<span>Master</span></div>
        <div class="boite-user">
            <?php if (estConnecte()) { ?>
                <span class="nom-user">Connecte : <strong><?= htmlspecialchars($_SESSION['prenom']) ?></strong></span>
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

    <div class="bandeau-accueil">
        <h1>Teste tes connaissances !</h1>
        <p>Un QCM de 10 questions piochees au hasard dans notre banque de questions : culture generale, informatique, reseaux, jeux video...</p>
        <a href="qcm.php?nouveau=1" class="bouton-jouer">Lancer un nouveau QCM</a>
    </div>

    <div class="cartes-stats">
        <div class="carte-stat">
            <div class="chiffre"><?= $nbQuestions ?></div>
            <div class="libelle">Questions dans la banque</div>
        </div>
        <div class="carte-stat">
            <div class="chiffre"><?= $nbJoueurs ?></div>
            <div class="libelle">Joueurs inscrits</div>
        </div>
        <div class="carte-stat">
            <div class="chiffre"><?= $nbTentatives ?></div>
            <div class="libelle">QCM passes au total</div>
        </div>
        <?php if (estConnecte() && $moyenneUtilisateur !== null) { ?>
        <div class="carte-stat">
            <div class="chiffre"><?= number_format($moyenneUtilisateur, 1) ?>/20</div>
            <div class="libelle">Ta moyenne</div>
        </div>
        <?php } ?>
    </div>

</div>

</body>
</html>
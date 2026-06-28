<?php
include 'config.php';
include 'session.php';
obligerConnexion();

// si le formulaire est envoye, on corrige les reponses
if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    $idsQuestions = $_POST['questions'];
    $bonnesReponses = 0;

    foreach ($idsQuestions as $idq) {
        $req = $pdo->prepare("SELECT idr FROM reponses WHERE idq = ? AND verite = 1");
        $req->execute([$idq]);
        $bonneReponse = $req->fetchColumn();

        if (isset($_POST['reponse_' . $idq]) && $_POST['reponse_' . $idq] == $bonneReponse) {
            $bonnesReponses++;
        }
    }

    $note = $bonnesReponses * 2; // 10 questions -> note sur 20

    $pdo->prepare("INSERT INTO resultats (idu, note, date) VALUES (?, ?, NOW())")
        ->execute([$_SESSION['idu'], $note]);

    $_SESSION['derniere_note'] = $note;
    $_SESSION['dernieres_bonnes'] = $bonnesReponses;

    header("Location: resultat.php");
    exit();
}

// sinon, on tire 10 questions au hasard a afficher
$questions = $pdo->query("SELECT * FROM questions ORDER BY RAND() LIMIT 10")->fetchAll(PDO::FETCH_ASSOC);
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Jouer - QCM</title>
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
        <a href="qcm.php" class="actif">Jouer</a>
        <a href="historique.php">Historique</a>
    </div>

    <h1>Reponds aux 10 questions</h1>

    <form method="POST">
        <?php foreach ($questions as $q) { ?>
        <div class="bloc-question">
            <p class="texte-question"><?= htmlspecialchars($q['libelleQ']) ?></p>
            <input type="hidden" name="questions[]" value="<?= $q['idq'] ?>">

            <?php
            $reqR = $pdo->prepare("SELECT * FROM reponses WHERE idq = ?");
            $reqR->execute([$q['idq']]);
            foreach ($reqR->fetchAll(PDO::FETCH_ASSOC) as $r) {
            ?>
            <label class="option-reponse">
                <input type="radio" name="reponse_<?= $q['idq'] ?>" value="<?= $r['idr'] ?>" required>
                <?= htmlspecialchars($r['libeller']) ?>
            </label>
            <?php } ?>
        </div>
        <?php } ?>

        <button type="submit">Valider</button>
    </form>

</div>

</body>
</html>
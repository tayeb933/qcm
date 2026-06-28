<?php
include 'config.php';
include 'session.php';
obligerConnexion();

$NB_QUESTIONS = 10;

// 1) Soumission du formulaire : on corrige les reponses
if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['action'] ?? '') === 'valider') {

    $idsQuestions = $_SESSION['qcm_questions'] ?? [];

    if (empty($idsQuestions)) {
        header("Location: qcm.php?nouveau=1");
        exit();
    }

    $detail = [];
    $nbCorrectes = 0;

    foreach ($idsQuestions as $idq) {
        $reqQ = $pdo->prepare("SELECT * FROM questions WHERE idq = ?");
        $reqQ->execute([$idq]);
        $question = $reqQ->fetch(PDO::FETCH_ASSOC);

        $reqR = $pdo->prepare("SELECT * FROM reponses WHERE idq = ? ORDER BY idr");
        $reqR->execute([$idq]);
        $reponses = $reqR->fetchAll(PDO::FETCH_ASSOC);

        $idrChoisi      = $_POST['reponse_' . $idq] ?? null;
        $libelleChoisi  = "(aucune reponse)";
        $libelleCorrect = "";
        $estCorrecte    = false;

        foreach ($reponses as $r) {
            if ($r['verite'] == 1) $libelleCorrect = $r['libeller'];
            if ($idrChoisi !== null && $r['idr'] == $idrChoisi) {
                $libelleChoisi = $r['libeller'];
                $estCorrecte = ($r['verite'] == 1);
            }
        }

        if ($estCorrecte) $nbCorrectes++;

        $detail[] = [
            'question' => $question['libelleQ'],
            'choisie'  => $libelleChoisi,
            'correcte' => $libelleCorrect,
            'estBonne' => $estCorrecte,
        ];
    }

    $note = (int) round(($nbCorrectes / count($idsQuestions)) * 20);

    $pdo->prepare("INSERT INTO resultats (idu, note, date) VALUES (?, ?, NOW())")
        ->execute([$_SESSION['idu'], $note]);

    $_SESSION['dernier_resultat'] = [
        'note'   => $note,
        'total'  => count($idsQuestions),
        'bonnes' => $nbCorrectes,
        'detail' => $detail,
    ];
    unset($_SESSION['qcm_questions']);

    header("Location: resultat.php");
    exit();
}

// 2) Nouveau QCM : tirage au hasard de N questions, garde en session
if (isset($_GET['nouveau']) || empty($_SESSION['qcm_questions'])) {
    $ids = $pdo->query("SELECT idq FROM questions ORDER BY RAND() LIMIT $NB_QUESTIONS")
                ->fetchAll(PDO::FETCH_COLUMN);
    $_SESSION['qcm_questions'] = $ids;
}

// 3) recuperation des questions/reponses a afficher
$idsQuestions = $_SESSION['qcm_questions'];
$placeholders = implode(',', array_fill(0, count($idsQuestions), '?'));

$reqQ = $pdo->prepare("SELECT * FROM questions WHERE idq IN ($placeholders)");
$reqQ->execute($idsQuestions);
$questionsBrutes = $reqQ->fetchAll(PDO::FETCH_ASSOC);

// on remet les questions dans l'ordre du tirage
$questions = [];
foreach ($idsQuestions as $id) {
    foreach ($questionsBrutes as $q) {
        if ($q['idq'] == $id) { $questions[] = $q; break; }
    }
}

$reqR = $pdo->prepare("SELECT * FROM reponses WHERE idq IN ($placeholders) ORDER BY idq, idr");
$reqR->execute($idsQuestions);
$reponsesParQuestion = [];
foreach ($reqR->fetchAll(PDO::FETCH_ASSOC) as $r) {
    $reponsesParQuestion[$r['idq']][] = $r;
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Jouer - QCM</title>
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
        <a href="qcm.php" class="actif">Jouer au QCM</a>
        <a href="historique.php">Historique</a>
    </div>

    <h1 class="titre-page">Ton QCM</h1>

    <form method="POST">
        <input type="hidden" name="action" value="valider">

        <?php foreach ($questions as $i => $q) { ?>
        <div class="bloc-question">
            <div class="entete-question">
                <span class="numero">Question <?= $i + 1 ?>/<?= count($questions) ?></span>
                <span class="niveau <?= $q['niveau'] == 1 ? 'niveau-difficile' : 'niveau-facile' ?>">
                    <?= $q['niveau'] == 1 ? 'Difficile' : 'Facile' ?>
                </span>
            </div>
            <p class="texte-question"><?= htmlspecialchars($q['libelleQ']) ?></p>
            <div class="liste-reponses">
                <?php foreach ($reponsesParQuestion[$q['idq']] ?? [] as $r) { ?>
                <label class="option-reponse">
                    <input type="radio" name="reponse_<?= $q['idq'] ?>" value="<?= $r['idr'] ?>" required>
                    <?= htmlspecialchars($r['libeller']) ?>
                </label>
                <?php } ?>
            </div>
        </div>
        <?php } ?>

        <button type="submit" class="bouton-jouer">Valider mes reponses</button>
    </form>

</div>

</body>
</html>
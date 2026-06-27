<?php
include 'config.php';
include 'session.php';
obligerAdmin();
 
$message = "";
$type = "";
$action = $_POST['action'] ?? '';
 
// petite fonction pour enregistrer les 4 reponses d'une question (utilisee a l'ajout et a la modif)
function enregistrerReponses($pdo, $idq, $reponses, $bonne) {
    for ($i = 0; $i < 4; $i++) {
        $verite = ($i + 1 == $bonne) ? 1 : 0;
        $req = $pdo->prepare("INSERT INTO reponses (idq, libeller, verite) VALUES (?, ?, ?)");
        $req->execute([$idq, $reponses[$i], $verite]);
    }
}
 
if ($action === 'supprimer_user') {
    if ($_POST['idu'] == $_SESSION['idu']) {
        $message = "Impossible de supprimer votre propre compte."; $type = "erreur";
    } else {
        $pdo->prepare("DELETE FROM users WHERE idu = ?")->execute([$_POST['idu']]);
        $message = "Utilisateur supprime."; $type = "succes";
    }
}
 
if ($action === 'changer_blocage') {
    if ($_POST['idu'] == $_SESSION['idu']) {
        $message = "Impossible de vous bloquer vous meme."; $type = "erreur";
    } else {
        $pdo->prepare("UPDATE users SET bloque = ? WHERE idu = ?")->execute([$_POST['statut'], $_POST['idu']]);
        $message = $_POST['statut'] == 1 ? "Utilisateur bloque." : "Utilisateur debloque."; $type = "succes";
    }
}
 
if ($action === 'ajouter_question') {
    $reponses = [$_POST['reponse1'], $_POST['reponse2'], $_POST['reponse3'], $_POST['reponse4']];
    $pdo->prepare("INSERT INTO questions (libelleQ, niveau) VALUES (?, ?)")->execute([$_POST['texte_question'], $_POST['niveau']]);
    enregistrerReponses($pdo, $pdo->lastInsertId(), $reponses, $_POST['bonne_reponse']);
    $message = "Question ajoutee."; $type = "succes";
}
 
if ($action === 'modifier_question') {
    $idq = $_POST['idq'];
    $reponses = [$_POST['reponse1'], $_POST['reponse2'], $_POST['reponse3'], $_POST['reponse4']];
    $pdo->prepare("UPDATE questions SET libelleQ = ?, niveau = ? WHERE idq = ?")->execute([$_POST['texte_question'], $_POST['niveau'], $idq]);
 
    $ids = $pdo->prepare("SELECT idr FROM reponses WHERE idq = ? ORDER BY idr");
    $ids->execute([$idq]);
    $ids = $ids->fetchAll(PDO::FETCH_COLUMN);
 
    for ($i = 0; $i < 4; $i++) {
        $verite = ($i + 1 == $_POST['bonne_reponse']) ? 1 : 0;
        $pdo->prepare("UPDATE reponses SET libeller = ?, verite = ? WHERE idr = ?")->execute([$reponses[$i], $verite, $ids[$i]]);
    }
    $message = "Question modifiee."; $type = "succes";
}
 
if ($action === 'supprimer_question') {
    // les reponses liees partent automatiquement (ON DELETE CASCADE)
    $pdo->prepare("DELETE FROM questions WHERE idq = ?")->execute([$_POST['idq']]);
    $message = "Question supprimee."; $type = "succes";
}
 
// donnees a afficher
$users = $pdo->query("SELECT * FROM users ORDER BY idu")->fetchAll(PDO::FETCH_ASSOC);
$questions = $pdo->query("SELECT * FROM questions ORDER BY idq")->fetchAll(PDO::FETCH_ASSOC);
 
$reponsesParQuestion = [];
foreach ($pdo->query("SELECT * FROM reponses ORDER BY idq, idr") as $r) {
    $reponsesParQuestion[$r['idq']][] = $r;
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Administration - QCM</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
 
<div class="entete">
    <h1>Espace administrateur</h1>
    <a href="index.php" class="btn">Retour au site</a>
</div>
 
<?php if ($message) echo "<div class='msg $type'>" . htmlspecialchars($message) . "</div>"; ?>
 
<div class="section">
    <h2>Utilisateurs</h2>
    <table>
        <tr><th>Nom</th><th>Email</th><th>Statut</th><th>Actions</th></tr>
        <?php foreach ($users as $u) { ?>
        <tr>
            <td><?= htmlspecialchars($u['nom'].' '.$u['prenom']) ?></td>
            <td><?= htmlspecialchars($u['mail']) ?></td>
            <td>
                <?php if ($u['role'] == 2) echo "<span class='badge badge-admin'>Admin</span>"; ?>
                <?php if ($u['bloque'] == 1) echo "<span class='badge badge-bloque'>Bloque</span>"; ?>
            </td>
            <td>
                <form method="POST" style="display:inline">
                    <input type="hidden" name="action" value="changer_blocage">
                    <input type="hidden" name="idu" value="<?= $u['idu'] ?>">
                    <input type="hidden" name="statut" value="<?= $u['bloque'] == 1 ? 0 : 1 ?>">
                    <button class="btn <?= $u['bloque'] == 1 ? 'btn-vert' : 'btn-orange' ?>">
                        <?= $u['bloque'] == 1 ? 'Debloquer' : 'Bloquer' ?>
                    </button>
                </form>
                <form method="POST" style="display:inline" onsubmit="return confirm('Supprimer ?')">
                    <input type="hidden" name="action" value="supprimer_user">
                    <input type="hidden" name="idu" value="<?= $u['idu'] ?>">
                    <button class="btn btn-rouge">Supprimer</button>
                </form>
            </td>
        </tr>
        <?php } ?>
    </table>
</div>
 
<div class="section">
    <h2>Ajouter une question</h2>
    <form method="POST">
        <input type="hidden" name="action" value="ajouter_question">
        <label>Question</label>
        <input type="text" name="texte_question" required>
        <label>Niveau</label>
        <select name="niveau"><option value="0">Facile</option><option value="1">Difficile</option></select>
        <div class="ligne-reponses">
            <?php for ($i = 1; $i <= 4; $i++) { ?>
                <div><label>Reponse <?= $i ?></label><input type="text" name="reponse<?= $i ?>" required></div>
            <?php } ?>
        </div>
        <label>Bonne reponse</label>
        <select name="bonne_reponse">
            <?php for ($i = 1; $i <= 4; $i++) echo "<option value='$i'>Reponse $i</option>"; ?>
        </select>
        <button type="submit">Ajouter</button>
    </form>
</div>
 
<div class="section">
    <h2>Questions existantes (<?= count($questions) ?>)</h2>
    <?php foreach ($questions as $q) {
        $reps = $reponsesParQuestion[$q['idq']] ?? [];
        $bonneActuelle = 1;
        foreach ($reps as $i => $r) if ($r['verite'] == 1) $bonneActuelle = $i + 1;
    ?>
    <details>
        <summary>#<?= $q['idq'] ?> - <?= htmlspecialchars($q['libelleQ']) ?></summary>
 
        <form method="POST">
            <input type="hidden" name="action" value="modifier_question">
            <input type="hidden" name="idq" value="<?= $q['idq'] ?>">
            <label>Question</label>
            <input type="text" name="texte_question" value="<?= htmlspecialchars($q['libelleQ']) ?>" required>
            <label>Niveau</label>
            <select name="niveau">
                <option value="0" <?= $q['niveau'] == 0 ? 'selected' : '' ?>>Facile</option>
                <option value="1" <?= $q['niveau'] == 1 ? 'selected' : '' ?>>Difficile</option>
            </select>
            <div class="ligne-reponses">
                <?php foreach ($reps as $i => $r) { ?>
                    <div><label>Reponse <?= $i + 1 ?></label>
                    <input type="text" name="reponse<?= $i + 1 ?>" value="<?= htmlspecialchars($r['libeller']) ?>" required></div>
                <?php } ?>
            </div>
            <label>Bonne reponse</label>
            <select name="bonne_reponse">
                <?php for ($i = 1; $i <= 4; $i++) { ?>
                    <option value="<?= $i ?>" <?= $bonneActuelle == $i ? 'selected' : '' ?>>Reponse <?= $i ?></option>
                <?php } ?>
            </select>
            <button type="submit">Enregistrer</button>
        </form>
 
        <form method="POST" onsubmit="return confirm('Supprimer cette question ?')" style="margin-top:8px">
            <input type="hidden" name="action" value="supprimer_question">
            <input type="hidden" name="idq" value="<?= $q['idq'] ?>">
            <button class="btn btn-rouge">Supprimer cette question</button>
        </form>
    </details>
    <?php } ?>
</div>
 
</body>
</html>

<?php
// connexion a la base de donnees
try {
    $pdo = new PDO("mysql:host=localhost;dbname=qcm;charset=utf8", "root", "");
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
} catch (PDOException $e) {
    die("Erreur de connexion : " . $e->getMessage());
}
?>

<?php
if (session_status() === PHP_SESSION_NONE) session_start();
 
function estConnecte() { return isset($_SESSION['idu']); }
function estAdmin() { return isset($_SESSION['role']) && $_SESSION['role'] == 2; }
 
function obligerConnexion() {
    if (!estConnecte()) { header("Location: connexion.php"); exit(); }
}
 
function obligerAdmin() {
    obligerConnexion();
    if (!estAdmin()) { header("Location: index.php"); exit(); }
}
?>

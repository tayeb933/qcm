<?php
include 'session.php';
session_destroy();
header("Location: connexion.php");
exit();
?>
 

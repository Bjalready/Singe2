Ce script PowerShell est un lanceur graphique (GUI) personnalisé développé avec Windows Forms pour exécuter des jeux d'arcade LaserDisc via l'émulateur Singe 2.
Voici l'analyse détaillée de son fonctionnement, bloc par bloc :

1. Configuration et Interface Graphique (Bloc 1)

• Chemins et environnement : Le script détecte son dossier racine et définit les emplacements de l'émulateur (Singe.exe), du dossier Roms, des images de fond (backgrounds), du catalogue (Singe2.xml), d'un profil de manette (Xpadder) et d'un fichier journal (singe2_launcher.log).
• Préparation : S'il détecte Xpadder et son profil associé, il le lance automatiquement en arrière-plan (/M pour minimisé) afin que les contrôles manette soient prêts.
• Design personnalisé : Il crée une fenêtre fixe (Forest Wood Edition) avec une palette de couleurs brun écorce et vert forêt.
• Liste dessinée sur mesure (OwnerDraw) : Au lieu d'utiliser l'affichage standard de Windows, le script redessine manuellement l'en-tête et chaque ligne du tableau (ListView) pour alterner les teintes de brun et surligner le jeu sélectionné en vert forêt avec une bordure verte claire.
• Boutons d'action : Trois boutons permettent de lancer le jeu sélectionné, d'ouvrir une fenêtre de logs ou de quitter l'application.

2. Chargement du catalogue et Arrière-plan dynamique (Bloc 2)

• Lecture du catalogue XML : Le script lit Singe2.xml et filtre uniquement les jeux marqués comme actifs (enabled="Yes").
• Vérification des dossiers : Pour chaque jeu, il cherche un sous-dossier correspondant dans Roms. Il affiche alors « ● Prêt » si le dossier existe, ou « ✕ Dossier absent » (en gris) dans le cas contraire.
• Fond d'écran dynamique (Update-GameBackground) : À chaque changement de sélection dans la liste, le script cherche une image correspondant au nom du jeu (dans backgrounds ou directement dans le dossier du jeu). Il charge l'image en mémoire (sans verrouiller le fichier sur le disque), l'adapte à la fenêtre et applique un filtre brun semi-transparent par-dessus pour que le texte reste parfaitement lisible.

3. Exécution, Logs et Événements (Bloc 3)

• Détection des fichiers du jeu (Launch-SelectedGame) : Lorsqu'un jeu est lancé, le script fouille son dossier pour trouver :
	• Le script principal du jeu (.singe), en ignorant les fichiers système (menu.singe, framework.singe, etc.).
	• Le fichier vidéo ou d'index associé (.txt, .mp4, .m2v, .avi), en ignorant les aperçus (snap ou attract).
• Lancement de l'émulateur : Il convertit les chemins absolus en chemins relatifs et exécute Singe.exe avec les arguments -k -z -f (plein écran). La fenêtre du lanceur se masque pendant la partie ($Form.Hide()).
• Gestion des erreurs : Toutes les sorties console (stdout et stderr) de l'émulateur sont capturées et enregistrées dans le fichier .log. À la fermeture du jeu, le lanceur réapparaît et affiche une alerte avec les dernières lignes du journal si l'émulateur a rencontré une erreur (ExitCode différent de 0).
• Contrôles utilisateur : Le lancement peut se faire via le bouton Lancer, un double-clic sur la ligne, ou la touche Entrée. Le bouton Voir le Log affiche les 50 dernières lignes du journal dans une fenêtre dédiée.

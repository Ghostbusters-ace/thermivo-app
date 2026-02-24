# Présentation du Projet Thermivo et Réponse au Besoin

**Auteur:** MALIVERT Judin

**Client:** Société Carlet

**Projet:** Thermivo

**Version:** 1.0

**Date:** 24/05/2024

---

## 1. Introduction

Ce document présente le projet **Thermivo**, une solution de gestion intelligente de bâtiments (*Smart Building*). Il expose l'opportunité de marché, la solution proposée par la Société Carlet, et la manière dont son architecture technique répond aux besoins des propriétaires modernes.

## 2. L'Opportunité : Moderniser la Gestion Immobilière

Le marché de la gestion immobilière fait face à un besoin croissant de modernisation. Les propriétaires et gestionnaires de parcs immobiliers manquent souvent d'outils centralisés et accessibles pour superviser leurs actifs en temps réel. La gestion de la consommation énergétique, le confort des occupants et la maintenance préventive sont des défis majeurs qui impactent directement la rentabilité et la valeur des biens.

Le besoin principal identifié est donc une solution :
*   **Centralisée** : pour gérer plusieurs bâtiments et pièces depuis une seule interface.
*   **Temps réel** : pour réagir instantanément aux événements (une chute de température, un système de ventilation activé).
*   **Accessible à distance** : pour permettre une supervision complète depuis n'importe où, via un smartphone ou une tablette.

## 3. Notre Solution : Thermivo

Thermivo est une application mobile conçue pour répondre précisément à ces défis. Elle transforme le smartphone d'un propriétaire en un centre de commande pour ses bâtiments.

### Proposition de Valeur

La force de Thermivo réside dans sa capacité à offrir un **contrôle total et à distance**. L'utilisateur peut non seulement visualiser les données des capteurs (température, humidité, etc.) en temps réel, mais aussi interagir avec les systèmes du bâtiment (chauffage, ventilation) depuis n'importe où dans le monde, à condition de disposer d'une connexion Internet (Wi-Fi, 4G/5G).

L'application permet de :
*   **Optimiser la consommation d'énergie** en ajustant les paramètres à distance.
*   **Améliorer le confort et la sécurité** des occupants.
*   **Centraliser les informations** pour une gestion simplifiée et plus efficace.

## 4. Réponse Technique et Fonctionnelle

L'architecture de Thermivo a été pensée pour être à la fois robuste, évolutive et sécurisée, tout en garantissant une expérience utilisateur fluide.

### Communication en Temps Réel via MQTT

Le protocole **MQTT**, validé lors de la phase de démonstrateur (PoC), est conservé comme pilier de notre communication temps réel. Ce choix est stratégique :
*   **Léger et efficace** : Il consomme peu de bande passante, ce qui est idéal pour les objets connectés (IoT) et les applications mobiles.
*   **Fiable** : Il assure la livraison des messages même sur des réseaux instables.
*   **Instantané** : Il permet une communication bidirectionnelle quasi instantanée entre l'application et les équipements du bâtiment.

Grâce à l'utilisation d'un broker MQTT hébergé dans le cloud, Thermivo s'affranchit des contraintes du réseau local. **L'utilisateur interagit avec ses bâtiments à distance, que ce soit depuis son bureau ou en déplacement à l'étranger.**

### Plateforme Applicative

*   **Framework Flutter** : Le choix de Flutter permet de développer une seule base de code pour Android et iOS, réduisant les coûts et les délais de mise sur le marché tout en offrant une interface utilisateur moderne et performante.
*   **Backend Supabase** : Supabase fournit une solution backend complète et scalable. Il gère l'authentification des utilisateurs, la base de données PostgreSQL pour stocker les informations des bâtiments et l'historique des données, ainsi que des API sécurisées. Cette approche "Backend-as-a-Service" permet de se concentrer sur l'expérience applicative.

## 5. Conclusion

Thermivo n'est pas simplement une application de supervision. C'est une plateforme de gestion complète qui apporte une valeur ajoutée tangible aux propriétaires immobiliers. En combinant une interface intuitive, une communication temps réel robuste et un accès distant universel, Thermivo se positionne comme une solution d'avenir pour le *Smart Building*.

La Société Carlet, en investissant dans Thermivo, répond à un besoin clair du marché en proposant un outil puissant, moderne et accessible.

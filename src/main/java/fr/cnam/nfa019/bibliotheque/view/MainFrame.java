package fr.cnam.nfa019.bibliotheque.view;
import javax.swing.*;import java.awt.*;
public class MainFrame extends JFrame{public MainFrame(){super("Gestion de Bibliothèque - CNAM NFA019");setDefaultCloseOperation(WindowConstants.EXIT_ON_CLOSE);setSize(1050,650);setLocationRelativeTo(null);JTabbedPane tabs=new JTabbedPane();tabs.addTab("Clients / Adhérents",new ClientsPanel());tabs.addTab("Livres",new LivresPanel());tabs.addTab("Emprunts & Retours",new GestionEmpruntsPanel());add(tabs,BorderLayout.CENTER);}}

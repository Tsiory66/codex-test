package fr.cnam.nfa019.bibliotheque.view;

import javax.swing.*;import javax.swing.table.DefaultTableModel;import java.awt.*;

public abstract class EntityTablePanel extends JPanel{
 protected final DefaultTableModel model;protected final JTable table;protected final JTextField searchField=new JTextField(20);
 protected EntityTablePanel(String[] cols){super(new BorderLayout(8,8));model=new DefaultTableModel(cols,0){@Override public boolean isCellEditable(int r,int c){return false;}};table=new JTable(model);add(new JScrollPane(table),BorderLayout.CENTER);}
 protected JPanel toolbar(){JPanel p=new JPanel(new FlowLayout(FlowLayout.LEFT));p.add(new JLabel("Recherche:"));p.add(searchField);return p;}
 protected void message(String m){JOptionPane.showMessageDialog(this,m);}protected void error(Exception e){JOptionPane.showMessageDialog(this,e.getMessage(),"Erreur",JOptionPane.ERROR_MESSAGE);} }

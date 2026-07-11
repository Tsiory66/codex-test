package fr.cnam.nfa019.bibliotheque.controller;
import fr.cnam.nfa019.bibliotheque.dao.ClientDAO;import fr.cnam.nfa019.bibliotheque.model.Client;import java.sql.SQLException;import java.util.List;
public class ClientController{private final ClientDAO dao=new ClientDAO();public List<Client> lister()throws SQLException{return dao.findAll();}public List<Client> rechercher(String q)throws SQLException{return dao.search(q);}public void enregistrer(Client c)throws SQLException{if(c.getIdClient()==0)dao.create(c);else dao.update(c);}public void supprimer(int id)throws SQLException{dao.delete(id);}}

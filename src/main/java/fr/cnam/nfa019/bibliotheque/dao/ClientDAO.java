package fr.cnam.nfa019.bibliotheque.dao;

import fr.cnam.nfa019.bibliotheque.config.DatabaseConnection;
import fr.cnam.nfa019.bibliotheque.model.Client;
import java.sql.*;import java.util.*;

public class ClientDAO {
 public void create(Client c) throws SQLException {String sql="INSERT INTO client(nom,prenom,email,telephone) VALUES(?,?,?,?)";try(Connection cn=DatabaseConnection.getInstance().getConnection();PreparedStatement ps=cn.prepareStatement(sql)){ps.setString(1,c.getNom());ps.setString(2,c.getPrenom());ps.setString(3,c.getEmail());ps.setString(4,c.getTelephone());ps.executeUpdate();}}
 public List<Client> findAll() throws SQLException {List<Client> out=new ArrayList<>();String sql="SELECT * FROM client ORDER BY nom, prenom";try(Connection cn=DatabaseConnection.getInstance().getConnection();PreparedStatement ps=cn.prepareStatement(sql);ResultSet rs=ps.executeQuery()){while(rs.next())out.add(map(rs));}return out;}
 public List<Client> search(String q) throws SQLException {List<Client> out=new ArrayList<>();String sql="SELECT * FROM client WHERE nom LIKE ? OR prenom LIKE ? OR email LIKE ? ORDER BY nom";try(Connection cn=DatabaseConnection.getInstance().getConnection();PreparedStatement ps=cn.prepareStatement(sql)){String p="%"+q+"%";ps.setString(1,p);ps.setString(2,p);ps.setString(3,p);try(ResultSet rs=ps.executeQuery()){while(rs.next())out.add(map(rs));}}return out;}
 public void update(Client c) throws SQLException {String sql="UPDATE client SET nom=?, prenom=?, email=?, telephone=? WHERE id_client=?";try(Connection cn=DatabaseConnection.getInstance().getConnection();PreparedStatement ps=cn.prepareStatement(sql)){ps.setString(1,c.getNom());ps.setString(2,c.getPrenom());ps.setString(3,c.getEmail());ps.setString(4,c.getTelephone());ps.setInt(5,c.getIdClient());ps.executeUpdate();}}
 public void delete(int id) throws SQLException {try(Connection cn=DatabaseConnection.getInstance().getConnection();PreparedStatement ps=cn.prepareStatement("DELETE FROM client WHERE id_client=?")){ps.setInt(1,id);ps.executeUpdate();}}
 private Client map(ResultSet rs)throws SQLException{return new Client(rs.getInt("id_client"),rs.getString("nom"),rs.getString("prenom"),rs.getString("email"),rs.getString("telephone"));}
}

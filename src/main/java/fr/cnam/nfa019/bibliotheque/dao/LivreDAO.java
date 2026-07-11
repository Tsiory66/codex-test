package fr.cnam.nfa019.bibliotheque.dao;

import fr.cnam.nfa019.bibliotheque.config.DatabaseConnection;import fr.cnam.nfa019.bibliotheque.model.Livre;import java.sql.*;import java.util.*;

public class LivreDAO {
 public void create(Livre l)throws SQLException{String sql="INSERT INTO livre(isbn,titre,auteur,disponible) VALUES(?,?,?,?)";try(Connection cn=DatabaseConnection.getInstance().getConnection();PreparedStatement ps=cn.prepareStatement(sql)){ps.setString(1,l.getIsbn());ps.setString(2,l.getTitre());ps.setString(3,l.getAuteur());ps.setBoolean(4,l.isDisponible());ps.executeUpdate();}}
 public List<Livre> findAll()throws SQLException{List<Livre> out=new ArrayList<>();try(Connection cn=DatabaseConnection.getInstance().getConnection();PreparedStatement ps=cn.prepareStatement("SELECT * FROM livre ORDER BY titre");ResultSet rs=ps.executeQuery()){while(rs.next())out.add(map(rs));}return out;}
 public List<Livre> findAvailable()throws SQLException{List<Livre> out=new ArrayList<>();try(Connection cn=DatabaseConnection.getInstance().getConnection();PreparedStatement ps=cn.prepareStatement("SELECT * FROM livre WHERE disponible=TRUE ORDER BY titre");ResultSet rs=ps.executeQuery()){while(rs.next())out.add(map(rs));}return out;}
 public List<Livre> search(String q)throws SQLException{List<Livre> out=new ArrayList<>();String sql="SELECT * FROM livre WHERE isbn LIKE ? OR titre LIKE ? OR auteur LIKE ? ORDER BY titre";try(Connection cn=DatabaseConnection.getInstance().getConnection();PreparedStatement ps=cn.prepareStatement(sql)){String p="%"+q+"%";ps.setString(1,p);ps.setString(2,p);ps.setString(3,p);try(ResultSet rs=ps.executeQuery()){while(rs.next())out.add(map(rs));}}return out;}
 public void update(Livre l)throws SQLException{String sql="UPDATE livre SET isbn=?, titre=?, auteur=?, disponible=? WHERE id_livre=?";try(Connection cn=DatabaseConnection.getInstance().getConnection();PreparedStatement ps=cn.prepareStatement(sql)){ps.setString(1,l.getIsbn());ps.setString(2,l.getTitre());ps.setString(3,l.getAuteur());ps.setBoolean(4,l.isDisponible());ps.setInt(5,l.getIdLivre());ps.executeUpdate();}}
 public void updateDisponibilite(Connection cn,int id,boolean d)throws SQLException{try(PreparedStatement ps=cn.prepareStatement("UPDATE livre SET disponible=? WHERE id_livre=?")){ps.setBoolean(1,d);ps.setInt(2,id);ps.executeUpdate();}}
 public void delete(int id)throws SQLException{try(Connection cn=DatabaseConnection.getInstance().getConnection();PreparedStatement ps=cn.prepareStatement("DELETE FROM livre WHERE id_livre=?")){ps.setInt(1,id);ps.executeUpdate();}}
 private Livre map(ResultSet rs)throws SQLException{return new Livre(rs.getInt("id_livre"),rs.getString("isbn"),rs.getString("titre"),rs.getString("auteur"),rs.getBoolean("disponible"));}
}

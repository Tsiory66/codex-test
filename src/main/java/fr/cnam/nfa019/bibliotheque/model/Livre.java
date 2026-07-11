package fr.cnam.nfa019.bibliotheque.model;

public class Livre {
    private int idLivre;
    private String isbn;
    private String titre;
    private String auteur;
    private boolean disponible;

    public Livre() { }
    public Livre(int idLivre, String isbn, String titre, String auteur, boolean disponible) {
        this.idLivre = idLivre; this.isbn = isbn; this.titre = titre; this.auteur = auteur; this.disponible = disponible;
    }
    public int getIdLivre() { return idLivre; }
    public void setIdLivre(int idLivre) { this.idLivre = idLivre; }
    public String getIsbn() { return isbn; }
    public void setIsbn(String isbn) { this.isbn = isbn; }
    public String getTitre() { return titre; }
    public void setTitre(String titre) { this.titre = titre; }
    public String getAuteur() { return auteur; }
    public void setAuteur(String auteur) { this.auteur = auteur; }
    public boolean isDisponible() { return disponible; }
    public void setDisponible(boolean disponible) { this.disponible = disponible; }
    @Override public String toString() { return idLivre + " - " + titre + (disponible ? " (Disponible)" : " (Emprunté)"); }
}
